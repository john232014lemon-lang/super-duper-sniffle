import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/mock_food_banks.dart';
import '../data/catalog_store.dart';
import '../data/shift_store.dart';
import '../models/food_bank.dart';
import '../widgets/bushel_navigation_bar.dart';
import 'food_bank_detail_screen.dart';

class FoodBankMapScreen extends StatefulWidget {
  const FoodBankMapScreen({super.key});

  @override
  State<FoodBankMapScreen> createState() => _FoodBankMapScreenState();
}

class _FoodBankMapScreenState extends State<FoodBankMapScreen> {
  static const _houstonCenter = LatLng(29.7604, -95.3698);

  final _mapController = MapController();
  final Set<String> _expandedGroups = {};
  FoodBank? _selectedBank;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _toggleGroup(String group, List<FoodBank> banks) {
    final expanding = !_expandedGroups.contains(group);
    setState(() {
      expanding ? _expandedGroups.add(group) : _expandedGroups.remove(group);
    });
    if (!expanding) return;
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: [
          for (final bank in banks)
            if (bank.group == group) bank.location,
        ],
        padding: const EdgeInsets.fromLTRB(60, 140, 60, 120),
        maxZoom: 13.5,
      ),
    );
  }

  void _selectBank(FoodBank bank) => setState(() => _selectedBank = bank);

  void _openDetails(FoodBank bank) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FoodBankDetailScreen(foodBank: bank),
      ),
    );
  }

  void _showLocationComingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Find my location is coming soon.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.maybeOf(context);
    final banks = catalog?.banks ?? mockFoodBanks;
    if (catalog != null &&
        (catalog.banksLoading || catalog.banksFailed || banks.isEmpty)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Food banks nearby')),
        body: Center(child: CatalogStatus(store: catalog)),
        bottomNavigationBar: const BushelNavigationBar(selectedIndex: 1),
      );
    }
    final selectedBank = _selectedBank == null
        ? null
        : banks
              .where(
                (bank) => bank.id != null
                    ? bank.id == _selectedBank!.id
                    : identical(bank, _selectedBank),
              )
              .firstOrNull;
    final keyRows = _mapKeyRows(banks, _expandedGroups);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Food banks nearby'),
            Text(
              catalog == null ? 'Houston, TX' : 'Published locations',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: catalog != null
                      ? banks.first.location
                      : _houstonCenter,
                  initialZoom: 13.5,
                  minZoom: 3,
                  maxZoom: 18,
                  onTap: (_, _) => setState(() => _selectedBank = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.bushel.bushel',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final bank in banks)
                        Marker(
                          point: bank.location,
                          width: 64,
                          height: 64,
                          child: _MapPin(
                            foodBank: bank,
                            selected: identical(selectedBank, bank),
                            onTap: () => _selectBank(bank),
                          ),
                        ),
                    ],
                  ),
                  Builder(
                    builder: (context) {
                      final camera = MapCamera.of(context);
                      return Stack(
                        children: [
                          Positioned(
                            top: 82,
                            left: 14,
                            child: _MapKey(
                              rows: keyRows,
                              directions: [
                                for (
                                  var index = 0;
                                  index < keyRows.length;
                                  index++
                                )
                                  if (keyRows[index].bank case final bank?)
                                    _directionTo(
                                      camera.latLngToScreenOffset(
                                        bank.location,
                                      ),
                                      index,
                                    )
                                  else
                                    0,
                              ],
                              onBankSelected: _selectBank,
                              onGroupSelected: (group) =>
                                  _toggleGroup(group, banks),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: 14,
                left: 14,
                right: 14,
                child: Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Color(0xFF718078)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Explore ${banks.length} food banks',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 82,
                right: 14,
                child: FloatingActionButton.small(
                  heroTag: 'find-location',
                  tooltip: 'Find my location',
                  onPressed: _showLocationComingSoon,
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF126D3A),
                  child: const Icon(Icons.my_location),
                ),
              ),
              if (selectedBank != null)
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 18,
                  child: _BankPreview(
                    foodBank: selectedBank,
                    onTap: () => _openDetails(selectedBank),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BushelNavigationBar(selectedIndex: 1),
    );
  }

  double _directionTo(Offset destination, int index) {
    final arrowCenter = Offset(28, 121 + (index * 28));
    final delta = destination - arrowCenter;
    return math.atan2(delta.dy, delta.dx);
  }
}

/// A group heading (no bank) or a selectable location in the map key.
class _MapKeyRow {
  const _MapKeyRow.group(this.group, this.count, this.expanded) : bank = null;
  const _MapKeyRow.bank(this.bank) : group = null, count = 0, expanded = false;

  final String? group;
  final int count;
  final bool expanded;
  final FoodBank? bank;
}

/// Lists grouped locations once, beneath their shared heading.
List<_MapKeyRow> _mapKeyRows(List<FoodBank> banks, Set<String> expanded) {
  final seen = <String>{};
  final rows = <_MapKeyRow>[];
  for (final bank in banks) {
    final group = bank.group;
    if (group == null) {
      rows.add(_MapKeyRow.bank(bank));
      continue;
    }
    if (!seen.add(group)) continue;
    final members = banks.where((other) => other.group == group).toList();
    final open = expanded.contains(group);
    rows.add(_MapKeyRow.group(group, members.length, open));
    if (open) rows.addAll(members.map(_MapKeyRow.bank));
  }
  return rows;
}

class _MapKey extends StatelessWidget {
  const _MapKey({
    required this.rows,
    required this.directions,
    required this.onBankSelected,
    required this.onGroupSelected,
  });
  final List<_MapKeyRow> rows;

  final List<double> directions;
  final ValueChanged<FoodBank> onBankSelected;
  final ValueChanged<String> onGroupSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white.withValues(alpha: 0.96),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MAP KEY',
              style: TextStyle(
                color: Color(0xFF718078),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            for (var index = 0; index < rows.length; index++)
              InkWell(
                onTap: () => rows[index].bank == null
                    ? onGroupSelected(rows[index].group!)
                    : onBankSelected(rows[index].bank!),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (rows[index].bank case final bank?) ...[
                        if (bank.group != null) const SizedBox(width: 14),
                        Transform.rotate(
                          angle: directions[index],
                          child: Icon(
                            Icons.arrow_right_alt_rounded,
                            color: bank.accent,
                            size: 22,
                          ),
                        ),
                      ] else
                        Icon(
                          rows[index].expanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          size: 22,
                        ),
                      const SizedBox(width: 3),
                      Text(
                        rows[index].bank?.locationLabel ??
                            '${rows[index].group} (${rows[index].count})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.foodBank,
    required this.selected,
    required this.onTap,
  });

  final FoodBank foodBank;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${foodBank.shortName} map marker',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: selected ? 1.12 : 1,
          child: Icon(
            Icons.location_on,
            color: foodBank.accent,
            size: 58,
            shadows: const [
              Shadow(color: Colors.white, blurRadius: 5),
              Shadow(color: Color(0x55000000), blurRadius: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _BankPreview extends StatelessWidget {
  const _BankPreview({required this.foodBank, required this.onTap});

  final FoodBank foodBank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: foodBank.accent.withValues(alpha: 0.15),
          child: Icon(foodBank.icon, color: foodBank.accent),
        ),
        title: Text(
          foodBank.locationLabel,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          '${foodBank.group == null ? '' : '${foodBank.group} · '}${foodBank.distance} · ${ShiftStore.instance.available.where((listing) => foodBank.id != null ? listing.foodBank.id == foodBank.id : listing.foodBank == foodBank).length} upcoming shifts',
        ),
        trailing: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 42),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          child: const Text('View'),
        ),
      ),
    );
  }
}
