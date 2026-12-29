import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/shift_store.dart';
import '../models/food_bank.dart';

/// A month calendar with one dot per food bank on each day. The dot uses the
/// bank's color and grows with the number of its shifts still open that day.
class ShiftCalendar extends StatelessWidget {
  const ShiftCalendar({
    super.key,
    required this.selectedDate,
    required this.shifts,
    required this.onSelected,
  });

  final DateTime selectedDate;
  final Iterable<ShiftListing> shifts;
  final ValueChanged<DateTime> onSelected;

  static const _maxDots = 6;

  static double _dotSize(int openShifts) => min(2.0 + 2 * openShifts, 10);

  void _moveMonth(int offset) {
    final first = DateTime(selectedDate.year, selectedDate.month + offset);
    final lastDay = DateTime(first.year, first.month + 1, 0).day;
    onSelected(
      DateTime(
        first.year,
        first.month,
        selectedDate.day > lastDay ? lastDay : selectedDate.day,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(selectedDate.year, selectedDate.month);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final offset = first.weekday - 1;
    final rows = ((offset + days) / 7).ceil();
    final localizations = MaterialLocalizations.of(context);
    // Room for the day number and two rows of dots at any text size.
    final cellHeight = 32 + MediaQuery.textScalerOf(context).scale(20);
    final openByDay = <int, Map<FoodBank, int>>{};
    for (final listing in shifts) {
      final date = listing.shift.scheduledDate;
      if (!listing.shift.isOpen ||
          date.year != first.year ||
          date.month != first.month) {
        continue;
      }
      final counts = openByDay[date.day] ??= {};
      counts[listing.foodBank] = (counts[listing.foodBank] ?? 0) + 1;
    }
    final banks = {
      for (final counts in openByDay.values) ...counts.keys,
    }.toList()..sort((a, b) => a.shortName.compareTo(b.shortName));
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: first.year == 2000 && first.month == 1
                  ? null
                  : () => _moveMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                localizations.formatMonthYear(first),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: first.year == 2100 && first.month == 12
                  ? null
                  : () => _moveMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Row(
          children: [
            for (final day in const [
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
              'Sun',
            ])
              Expanded(
                child: Center(
                  child: Text(day, style: const TextStyle(fontSize: 12)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final day = row * 7 + column - offset + 1;
                      if (day < 1 || day > days) {
                        return SizedBox(height: cellHeight + 4);
                      }
                      final date = DateTime(first.year, first.month, day);
                      final selected = day == selectedDate.day;
                      final counts = openByDay[day] ?? const {};
                      final open = [
                        for (final bank in banks)
                          if (counts[bank] case final count?) (bank, count),
                      ];
                      return Semantics(
                        selected: selected,
                        button: true,
                        label:
                            '${localizations.formatFullDate(date)}${open.map((entry) => ', ${entry.$1.shortName}: ${entry.$2} open shift${entry.$2 == 1 ? '' : 's'}').join()}',
                        child: ExcludeSemantics(
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Material(
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFFF0F6F1),
                              // An outline keeps every bank's color visible
                              // on the selected day.
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: selected
                                    ? const BorderSide(
                                        color: Color(0xFF12813E),
                                        width: 2.5,
                                      )
                                    : BorderSide.none,
                              ),
                              child: InkWell(
                                key: ValueKey(
                                  'calendar-${date.toIso8601String().substring(0, 10)}',
                                ),
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => onSelected(date),
                                child: SizedBox(
                                  height: cellHeight,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '$day',
                                        style: TextStyle(
                                          color: selected
                                              ? const Color(0xFF12813E)
                                              : null,
                                          fontWeight: selected
                                              ? FontWeight.w900
                                              : FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 2,
                                        runSpacing: 2,
                                        children: [
                                          for (final (bank, count) in open.take(
                                            _maxDots,
                                          ))
                                            _Dot(
                                              color: bank.accent,
                                              size: _dotSize(count),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final bank in banks)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Dot(color: bank.accent, size: 10),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      bank.shortName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        Row(
          children: [
            for (final count in const [1, 2, 3, 4]) ...[
              _Dot(color: const Color(0xFF718078), size: _dotSize(count)),
              const SizedBox(width: 3),
            ],
            const SizedBox(width: 3),
            const Expanded(
              child: Text(
                'Bigger dot = more shifts left',
                style: TextStyle(fontSize: 12),
              ),
            ),
            TextButton(
              onPressed: () => onSelected(DateUtils.dateOnly(DateTime.now())),
              child: const Text('Today'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
