import 'package:flutter/widgets.dart';

/// Data contract for a selectable KPI/status summary tile.
class CustomKpiCardData {
  const CustomKpiCardData({
    required this.statusKey,
    required this.label,
    required this.value,
    required this.icon,
    this.description,
    this.color,
  });

  final String statusKey;
  final String label;
  final String value;
  final IconData icon;
  final String? description;
  final Color? color;
}
