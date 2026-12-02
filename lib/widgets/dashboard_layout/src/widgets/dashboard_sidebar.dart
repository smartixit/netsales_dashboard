import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';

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
    final colors = context.colors;
    final itemStyle = FSidebarItemStyleDelta.delta(
      padding: EdgeInsetsGeometryDelta.value(
        const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 7),
      ),
      borderRadius: BorderRadius.circular(13),
      iconSpacing: 12,
      collapsibleIconSpacing: 9,
      childrenSpacing: 8,
      childrenPadding: EdgeInsetsGeometryDelta.value(
        const EdgeInsetsDirectional.only(start: 22, top: 7, end: 4),
      ),
    );

    final items = <Widget>[
      if (!collapsed) ...[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 8),
          child: Text(
            'مساحات المنصة',
            style: theme.typography.body.xs.copyWith(
              color: colors.skyAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.25,
            ),
          ),
        ),
      ],
      for (final item in navigation.items)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: DashboardSidebarNavigationItem(
            item: item,
            selectedNavigationId: selectedNavigationId,
            onNavigationSelected: onNavigationSelected,
            collapsed: collapsed,
          ),
        ),
      for (final group in navigation.groups)
        if (collapsed)
          for (final item in group.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: DashboardSidebarNavigationItem(
                item: item,
                selectedNavigationId: selectedNavigationId,
                onNavigationSelected: onNavigationSelected,
                collapsed: true,
              ),
            )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Builder(
              builder: (context) {
                final groupSelected = group.items.any(
                  (item) => item.containsId(selectedNavigationId ?? ''),
                );

                return FSidebarItem(
                  key: ValueKey<String>(
                    'navigation-group-${group.id ?? group.label}-$groupSelected',
                  ),
                  style: itemStyle,
                  selected: groupSelected,
                  initiallyExpanded: groupSelected,
                  icon: group.icon == null
                      ? null
                      : DashboardSidebarNavigationIcon(
                          icon: group.icon!,
                          selected: groupSelected,
                        ),
                  label: Text(
                    group.label,
                    style: theme.typography.body.sm.copyWith(
                      color: groupSelected
                          ? theme.colors.foreground
                          : theme.colors.mutedForeground,
                      fontWeight: groupSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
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
                );
              },
            ),
          ),
    ];

    return FSidebar(
      style: FSidebarStyleDelta.delta(
        constraints: BoxConstraints.tightFor(
          width: collapsed ? collapsedWidth : expandedWidth,
        ),
        decoration: DecorationDelta.value(
          BoxDecoration(
            color: colors.surface,
            border: BorderDirectional(
              end: BorderSide(
                color: theme.colors.border.withValues(alpha: 0.86),
                width: 1,
              ),
            ),
          ),
        ),
        headerPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.fromSTEB(13, 16, 13, 13),
        ),
        contentPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.fromSTEB(10, 5, 10, 16),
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
