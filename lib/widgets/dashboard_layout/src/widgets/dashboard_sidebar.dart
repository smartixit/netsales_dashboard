import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../models/dashboard_navigation_item.dart';
import 'dashboard_sidebar_navigation_item.dart';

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
      ...navigation.items.map(
        (item) => DashboardSidebarNavigationItem(
          item: item,
          selectedNavigationId: selectedNavigationId,
          onNavigationSelected: onNavigationSelected,
          collapsed: collapsed,
        ),
      ),
      for (final group in navigation.groups)
        FSidebarGroup(
          label: collapsed ? null : Text(group.label),
          children: group.items
              .map(
                (item) => DashboardSidebarNavigationItem(
                  item: item,
                  selectedNavigationId: selectedNavigationId,
                  onNavigationSelected: onNavigationSelected,
                  collapsed: collapsed,
                ),
              )
              .toList(growable: false),
        ),
    ];

    return FSidebar(
      style: FSidebarStyleDelta.delta(
        constraints: BoxConstraints.tightFor(
          width: collapsed ? collapsedWidth : expandedWidth,
        ),
      ),
      header: header,
      footer: footer,
      children: items,
    );
  }
}
