import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../models/dashboard_navigation_item.dart';

class DashboardSidebar extends StatelessWidget {
  const DashboardSidebar({
    required this.navigation,
    required this.selectedNavigationId,
    required this.onNavigationSelected,
    this.collapsed = false,
    this.expandedWidth = 264,
    this.collapsedWidth = 76,
    this.onCollapsedChanged,
    this.header,
    this.footer,
    this.expandedGroupIds = const {},
    this.onGroupExpansionChanged,
    super.key,
  });

  final DashboardNavigationSection navigation;
  final String? selectedNavigationId;
  final ValueChanged<String> onNavigationSelected;
  final bool collapsed;
  final double expandedWidth;
  final double collapsedWidth;
  final ValueChanged<bool>? onCollapsedChanged;
  final Widget? header;
  final Widget? footer;
  final Set<String> expandedGroupIds;
  final ValueChanged<String>? onGroupExpansionChanged;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      ...navigation.items.map(_buildItem),
      for (final group in navigation.groups)
        FSidebarGroup(
          label: Text(collapsed ? '' : group.label),
          children: group.items.map(_buildItem).toList(growable: false),
        ),
    ];

    return FSidebar(
      style: FSidebarStyleDelta.delta(
        constraints: BoxConstraints.tightFor(
          width: collapsed ? collapsedWidth : expandedWidth,
        ),
      ),
      header: collapsed ? null : header,
      footer: collapsed ? null : footer,
      children: items,
    );
  }

  FSidebarItem _buildItem(DashboardNavigationItem item) {
    final selected = _containsSelected(item);
    return FSidebarItem(
      selected: selected,
      initiallyExpanded: selected,
      icon: Icon(item.selectedIcon ?? item.icon),
      label: collapsed ? const SizedBox.shrink() : Text(item.label),
      onPress: item.enabled && !item.hasChildren
          ? () => onNavigationSelected(item.id)
          : null,
      children: item.children.map(_buildItem).toList(growable: false),
    );
  }

  bool _containsSelected(DashboardNavigationItem item) {
    if (item.id == selectedNavigationId) return true;
    return item.children.any(_containsSelected);
  }
}
