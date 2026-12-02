import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../models/dashboard_navigation_item.dart';

class DashboardSidebarNavigationItem extends StatelessWidget {
  const DashboardSidebarNavigationItem({
    super.key,
    required this.item,
    required this.selectedNavigationId,
    required this.onNavigationSelected,
    required this.collapsed,
  });

  final DashboardNavigationItem item;
  final String? selectedNavigationId;
  final ValueChanged<String> onNavigationSelected;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final selected = selectedNavigationId != null &&
        item.containsId(selectedNavigationId!);

    final navigationItem = FSidebarItem(
      style: FSidebarItemStyleDelta.delta(
        padding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 10),
        ),
        borderRadius: BorderRadius.circular(11),
        iconSpacing: 11,
        childrenSpacing: 5,
        childrenPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.only(start: 27, top: 5, end: 4),
        ),
      ),
      selected: selected,
      initiallyExpanded: selected,
      icon: Icon(selected ? item.selectedIcon ?? item.icon : item.icon, size: 18),
      label: collapsed
          ? const SizedBox.shrink()
          : Text(
              item.label,
              style: theme.typography.body.sm.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
      onPress: item.enabled && item.children.isEmpty
          ? () => onNavigationSelected(item.id)
          : null,
      children: item.children
          .map(
            (child) => DashboardSidebarNavigationItem(
              item: child,
              selectedNavigationId: selectedNavigationId,
              onNavigationSelected: onNavigationSelected,
              collapsed: collapsed,
            ),
          )
          .toList(growable: false),
    );

    if (!collapsed) return navigationItem;

    return Tooltip(
      message: item.tooltip ?? item.label,
      child: navigationItem,
    );
  }
}
