import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

class FoodBankShift {
  const FoodBankShift({
    this.id,
    this.startsAt,
    required this.title,
    required this.scheduledDate,
    required this.time,
    required this.station,
    this.instructions = '',
    required this.spotsLeft,
    this.registerUrl,
  });

  final String? id;
  final DateTime? startsAt;

  final String title;
  final DateTime scheduledDate;
  String get date {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[scheduledDate.weekday - 1]}, ${months[scheduledDate.month - 1]} ${scheduledDate.day}';
  }

  final String time;
  final String station;
  final String instructions;
  final int spotsLeft;

  /// Whether someone can still join. Shifts registered on the food bank's own
  /// site are only listed while they are open.
  bool get isOpen => registerUrl != null || spotsLeft > 0;

  /// Set when the food bank takes registrations on its own site. Bushel never
  /// books these shifts, so [spotsLeft] is only the shift's maximum size.
  final String? registerUrl;

  String get spotsLabel => registerUrl != null
      ? 'Up to $spotsLeft volunteers'
      : '$spotsLeft spots left';
}

/// Colors that tell food banks apart on cards, map pins and the calendar. All
/// stay readable behind white text and as small dots on a pale background.
const foodBankColors = [
  Color(0xFF12813E),
  Color(0xFF1F6FD1),
  Color(0xFFC2570C),
  Color(0xFF7B3FB8),
  Color(0xFFD0306F),
  Color(0xFF0B7F8C),
  Color(0xFF8A5A2B),
  Color(0xFF4A5560),
];

class FoodBank {
  const FoodBank({
    this.id,
    this.group,
    this.volunteerUrl,
    required this.name,
    required this.shortName,
    required this.description,
    required this.address,
    required this.hours,
    required this.distance,
    required this.location,
    required this.accent,
    required this.icon,
    required this.shifts,
  });

  final String? id;

  /// Parent organization shared by several locations, e.g. Houston Food Bank.
  final String? group;

  /// Official signup page, for banks whose shifts are listed elsewhere.
  final String? volunteerUrl;

  /// Name to show beneath the group heading, without repeating the group.
  String get locationLabel {
    final prefix = group;
    if (prefix == null || !shortName.startsWith(prefix)) return shortName;
    final rest = shortName
        .substring(prefix.length)
        .replaceFirst(RegExp(r'^[\s\-–—:]+'), '');
    return rest.isEmpty ? shortName : rest;
  }

  final String name;
  final String shortName;
  final String description;
  final String address;
  final String hours;
  final String distance;
  final LatLng location;
  final Color accent;
  final IconData icon;
  final List<FoodBankShift> shifts;
}
