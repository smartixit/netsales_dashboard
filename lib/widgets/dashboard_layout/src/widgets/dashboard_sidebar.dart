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
    final theme = context.theme;
    final itemStyle = FSidebarItemStyleDelta.delta(
      padding: EdgeInsetsGeometryDelta.value(
        const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 10),
      ),
      borderRadius: BorderRadius.circular(11),
      iconSpacing: 11,
      childrenSpacing: 5,
      childrenPadding: EdgeInsetsGeometryDelta.value(
        const EdgeInsetsDirectional.only(start: 27, top: 5, end: 4),
      ),
    );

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
        if (collapsed)
          ...group.items.map(
            (item) => DashboardSidebarNavigationItem(
              item: item,
              selectedNavigationId: selectedNavigationId,
              onNavigationSelected: onNavigationSelected,
              collapsed: true,
            ),
          )
        else
          FSidebarItem(
            key: ValueKey<String>(
              'navigation-group-${group.id ?? group.label}-'
              '${group.items.any((item) => item.containsId(selectedNavigationId ?? ''))}',
            ),
            style: itemStyle,
            selected: group.items.any(
              (item) => item.containsId(selectedNavigationId ?? ''),
            ),
            initiallyExpanded: group.items.any(
              (item) => item.containsId(selectedNavigationId ?? ''),
            ),
            icon: group.icon == null ? null : Icon(group.icon, size: 18),
            label: Text(
              group.label,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            children: group.items
                .map(
                  (item) => DashboardSidebarNavigationItem(
                    item: item,
                    selectedNavigationId: selectedNavigationId,
                    onNavigationSelected: onNavigationSelected,
                    collapsed: false,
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
        decoration: DecorationDelta.value(
          BoxDecoration(
            color: theme.colors.background,
            border: BorderDirectional(
              end: BorderSide(color: theme.colors.border, width: 1),
            ),
          ),
        ),
        headerPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.fromSTEB(14, 16, 14, 12),
        ),
        contentPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.fromSTEB(10, 10, 10, 16),
        ),
        footerPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 16),
        ),
      ),
      header: header,
      footer: footer,
      children: items,
    );
  }
}
