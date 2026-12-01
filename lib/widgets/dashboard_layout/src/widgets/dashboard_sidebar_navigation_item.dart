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
    final selected = selectedNavigationId != null &&
        item.containsId(selectedNavigationId!);

    return FSidebarItem(
      selected: selected,
      initiallyExpanded: selected,
      icon: Icon(selected ? item.selectedIcon ?? item.icon : item.icon),
      label: collapsed ? const SizedBox.shrink() : Text(item.label),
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
  }
}
