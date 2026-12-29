"""Import Houston Food Bank's open volunteer shifts for the demo.

Reads the public, documented Rosterfy API anonymously: published public events
and shifts that still have places. No volunteer data and no login is used.

Default: fetch, validate and print a summary; no database access.
--apply: create or refresh the bank records and shifts, and delete imported
upcoming shifts that are no longer open. Only `hfb-` shift documents are touched.
Uses the existing Firebase CLI login; never prints credentials.
Windows needs timezone data first: python -m pip install tzdata

Registration stays on the official site. These shifts have a registerUrl and no
Bushel group, so they cannot be booked inside Bushel.
"""
import argparse
from datetime import datetime, timedelta, timezone
import json
from pathlib import Path
import time
import urllib.parse
import urllib.request
from zoneinfo import ZoneInfo

from catalog_admin import ROOT, URL, bank_write
from firestore_rest import call

SITE = 'https://hfbvolunteer.rosterfy.com'
# Houston Food Bank's own sites, matched on the leading street number and ZIP.
# Partner clinics and senior centers that host distributions are skipped.
SITES = {
    ('535', '77029'): 'houston-food-bank-portwall',
    ('146', '77060'): 'houston-food-bank-knobcrest',
    ('1768', '77327'): 'houston-food-bank-trinity-river',
}
PREFIX = 'hfb-'
CREATOR = 'houston-food-bank-import'  # Not a user: nobody can manage these shifts.


def fetch(path, params):
    request = urllib.request.Request(
        SITE + '/api/v2/' + path + '?' + urllib.parse.urlencode(params),
        headers={'Accept': 'application/json'},
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        data = json.load(response)
    time.sleep(1.1)  # Documented limit is 60 requests a minute.
    return data


def open_shifts(event_id, today):
    page = 1
    while True:
        data = fetch('event/%s/shift' % event_id, {
            'page': page, 'per_page': 100,
            'sort_by': 'start_timestamp', 'sort_order': 'asc',
            'filter[0][attr]': 'filter:local_end_date',
            'filter[0][operator]': '>=', 'filter[0][value]': today,
            'filter[1][attr]': 'filter:demand_available',
            'filter[1][operator]': '=', 'filter[1][value]': 1,
        })
        for row in data['data']:
            yield row['object']
        if not data.get('next_page_url'):
            return
        page += 1


def clock(value):
    return value.strftime('%I:%M %p').lstrip('0')


def minimum_age(event):
    years = str(event.get('minimum_age') or '').split(':')[0]
    return 'Ages %s+. ' % years if years.isdigit() and years != '0' else ''


def site_for(shift, event):
    # A shift without its own address uses the event's.
    for source in (shift, event):
        address = source.get('address') or {}
        street = (address.get('street_address_1') or '').strip()
        if street:
            bank = SITES.get((street.split()[0], address.get('postcode')))
            return bank, street + ', ' + (address.get('city') or '')
    return None, ''


def load(days):
    now = datetime.now(timezone.utc)
    limit = now + timedelta(days=days)
    central = ZoneInfo('America/Chicago')
    shifts, skipped = {}, 0
    for row in fetch('event', {}):
        event = row['object']
        for shift in open_shifts(event['id'], now.astimezone(central).date().isoformat()):
            if not shift.get('start_timestamp') or not shift.get('end_timestamp'):
                continue
            start = datetime.fromisoformat(shift['start_timestamp']).replace(tzinfo=timezone.utc)
            end = datetime.fromisoformat(shift['end_timestamp']).replace(tzinfo=timezone.utc)
            if start > limit:
                break  # Sorted by start.
            if start <= now or shift.get('is_cancelled'):
                continue
            bank, address = site_for(shift, event)
            if bank is None:
                skipped += 1
                continue
            zone = ZoneInfo(shift.get('timezone') or 'America/Chicago')
            start, end = start.astimezone(zone), end.astimezone(zone)
            shifts[PREFIX + str(shift['id'])] = {
                'bankId': bank,
                'title': event['name'].strip()[:40],
                'station': (shift.get('name') or 'Volunteer shift').strip()[:30],
                'start': start,
                'capacity': int(shift.get('max_demand') or 0),
                'registerUrl': SITE + '/event/' + event['token'],
                'instructions': '%s-%s Central at %s. %sRegister with Houston Food Bank on its official site.' % (
                    clock(start), clock(end), address, minimum_age(event)),
            }
    return shifts, skipped


def shift_write(shift_id, shift):
    start = shift['start']
    text = {k: shift[k] for k in ('bankId', 'title', 'station', 'instructions', 'registerUrl')}
    text.update(creatorUid=CREATOR, time=start.strftime('%H:%M'))
    fields = {k: {'stringValue': v} for k, v in text.items()}
    fields.update({
        'date': {'timestampValue': start.strftime('%Y-%m-%dT00:00:00Z')},
        'startsAt': {'timestampValue': start.astimezone(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')},
        'utcOffsetMinutes': {'integerValue': str(int(start.utcoffset().total_seconds() // 60))},
        'capacity': {'integerValue': str(shift['capacity'])},
        'signupCount': {'integerValue': '0'},
    })
    return {'update': {'name': ROOT + '/shifts/' + shift_id, 'fields': fields}}


def imported_ids(token):
    page = ''
    while True:
        result = call(URL + '/shifts?pageSize=300&mask.fieldPaths=bankId'
                      + ('&pageToken=' + urllib.parse.quote(page) if page else ''), token=token)
        for doc in result.get('documents', []):
            shift_id = doc['name'].rsplit('/', 1)[1]
            if shift_id.startswith(PREFIX):
                yield shift_id
        page = result.get('nextPageToken', '')
        if not page:
            return


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--apply', action='store_true', help='write to the live database')
    parser.add_argument('--days', type=int, default=30, choices=range(1, 91), metavar='1-90')
    args = parser.parse_args()

    banks = json.loads(Path(__file__).with_name('houston_food_bank.json').read_text(encoding='utf-8'))
    writes = []
    for bank in banks:
        write = bank_write(bank)
        del write['currentDocument']  # Refresh rather than create-only.
        writes.append(write)
    shifts, skipped = load(args.days)
    if not shifts:
        raise SystemExit('No open shifts were returned; nothing was changed.')
    writes += [shift_write(shift_id, shift) for shift_id, shift in shifts.items()]
    for bank in banks:
        rows = [s for s in shifts.values() if s['bankId'] == bank['id']]
        print('%s: %s open shifts' % (bank['name'], len(rows)))
        for row in rows[:3]:
            print('  %s | %s | %s | up to %s' % (
                row['start'].strftime('%a %b %d %H:%M'), row['title'], row['station'], row['capacity']))
    print('%s shifts at partner sites were skipped.' % skipped)
    if not args.apply:
        print('Preview only. No database reads or writes.')
        return

    token = json.loads((Path.home() / '.config/configstore/firebase-tools.json').read_text(encoding='utf-8'))['tokens']['access_token']
    stale = [i for i in imported_ids(token) if i not in shifts]
    writes += [{'delete': ROOT + '/shifts/' + i} for i in stale]
    for index in range(0, len(writes), 400):
        call(URL + ':commit', 'POST', {'writes': writes[index:index + 400]}, token)
    print('Saved %s banks and %s shifts; removed %s that are past or no longer open.' % (
        len(banks), len(shifts), len(stale)))


if __name__ == '__main__':
    main()
