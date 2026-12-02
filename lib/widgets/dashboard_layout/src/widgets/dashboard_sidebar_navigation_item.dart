import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';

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
          collapsed
              ? EdgeInsets.zero
              : const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
        ),
        borderRadius: BorderRadius.circular(13),
        iconSpacing: collapsed ? 0 : 12,
        childrenSpacing: 8,
        childrenPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.only(start: 22, top: 7, end: 4),
        ),
      ),
      selected: selected,
      initiallyExpanded: selected,
      icon: DashboardSidebarNavigationIcon(
        icon: selected ? item.selectedIcon ?? item.icon : item.icon,
        selected: selected,
      ),
      label: collapsed
          ? const SizedBox.shrink()
          : Text(
              item.label,
              style: theme.typography.body.sm.copyWith(
                color: selected
                    ? theme.colors.foreground
                    : theme.colors.mutedForeground,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class DashboardSidebarNavigationIcon extends StatelessWidget {
  const DashboardSidebarNavigationIcon({
    required this.icon,
    required this.selected,
    super.key,
  });

  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.primary : const Color(0x00000000),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: selected
              ? colors.executiveGoldAccent.withValues(alpha: 0.42)
              : const Color(0x00000000),
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.22),
                  blurRadius: 11,
                  offset: const Offset(0, 3),
                ),
              ]
            : const [],
      ),
      child: Icon(
        icon,
        size: 18,
        color: selected ? colors.onPrimary : theme.colors.mutedForeground,
      ),
    );
  }
}
