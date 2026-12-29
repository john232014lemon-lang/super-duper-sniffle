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

  /// Set when the food bank takes registrations on its own site. Bushel never
  /// books these shifts, so [spotsLeft] is only the shift's maximum size.
  final String? registerUrl;

  String get spotsLabel => registerUrl != null
      ? 'Up to $spotsLeft volunteers'
      : '$spotsLeft spots left';
}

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
