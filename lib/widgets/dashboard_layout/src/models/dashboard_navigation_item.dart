import 'package:flutter/widgets.dart';

@immutable
class DashboardNavigationItem {
  const DashboardNavigationItem({
    required this.id,
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.enabled = true,
    this.badge,
    this.tooltip,
    this.children = const [],
  }) : assert(id != '');

  final String id;
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final bool enabled;
  final String? badge;
  final String? tooltip;
  final List<DashboardNavigationItem> children;

  bool get hasChildren => children.isNotEmpty;

  /// Returns this item and all descendants in their declared navigation order.
  Iterable<DashboardNavigationItem> get flattenedItems sync* {
    yield this;
    for (final child in children) {
      yield* child.flattenedItems;
    }
  }

  /// Returns whether this item or one of its descendants matches [targetId].
  bool containsId(String targetId) =>
      id == targetId || children.any((child) => child.containsId(targetId));
}

@immutable
class DashboardNavigationGroup {
  const DashboardNavigationGroup({
    required this.label,
    required this.items,
    this.id,
    this.icon,
  });

  final String? id;
  final String label;
  final IconData? icon;
  final List<DashboardNavigationItem> items;
}

@immutable
class DashboardNavigationSection {
  const DashboardNavigationSection({
    this.groups = const [],
    this.items = const [],
  });

  final List<DashboardNavigationGroup> groups;
  final List<DashboardNavigationItem> items;
}
