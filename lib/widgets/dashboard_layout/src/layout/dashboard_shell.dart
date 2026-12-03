import 'dart:async';

import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';

import '../config/dashboard_layout_config.dart';
import '../models/dashboard_breadcrumb.dart';
import '../models/dashboard_navigation_item.dart';
import '../models/dashboard_user_profile.dart';
import '../widgets/dashboard_page_header.dart';
import '../widgets/dashboard_sidebar.dart';
import '../widgets/dashboard_topbar.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({
    required this.child,
    required this.navigation,
    required this.selectedNavigationId,
    required this.onNavigationSelected,
    this.config = const DashboardLayoutConfig(),
    this.sidebarHeader,
    this.sidebarFooter,
    this.topbarLeading,
    this.topbarContext,
    this.search,
    this.notifications,
    this.topbarActions,
    this.profile,
    this.onProfileTap,
    this.onProfileLogout,
    this.breadcrumbs = const [],
    this.onBreadcrumbTap,
    this.pageHeader,
    this.sidebarCollapsed,
    this.onSidebarCollapsedChanged,
    this.expandedGroupIds = const {},
    this.onGroupExpansionChanged,
    this.content,
    super.key,
  });

  final Widget child;
  final DashboardNavigationSection navigation;
  final String? selectedNavigationId;
  final ValueChanged<String> onNavigationSelected;
  final DashboardLayoutConfig config;
  final Widget? sidebarHeader;
  final Widget? sidebarFooter;
  final Widget? topbarLeading;
  final Widget? topbarContext;
  final Widget? search;
  final Widget? notifications;
  final List<Widget>? topbarActions;
  final DashboardUserProfile? profile;
  final VoidCallback? onProfileTap;
  final VoidCallback? onProfileLogout;
  final List<DashboardBreadcrumb> breadcrumbs;
  final ValueChanged<String>? onBreadcrumbTap;
  final DashboardPageHeaderData? pageHeader;
  final bool? sidebarCollapsed;
  final ValueChanged<bool>? onSidebarCollapsedChanged;
  final Set<String> expandedGroupIds;
  final ValueChanged<String>? onGroupExpansionChanged;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveCollapsed = sidebarCollapsed ??
            (config.initiallyCollapsed ||
                constraints.maxWidth < config.mobileBreakpoint);
        return FScaffold(
          childPad: false,
          sidebar: DashboardSidebar(
            navigation: navigation,
            selectedNavigationId: selectedNavigationId,
            onNavigationSelected: onNavigationSelected,
            collapsed: effectiveCollapsed,
            expandedWidth: config.expandedSidebarWidth,
            collapsedWidth: config.collapsedSidebarWidth,
            onCollapsedChanged: onSidebarCollapsedChanged,
            header: sidebarHeader,
            footer: sidebarFooter,
            expandedGroupIds: expandedGroupIds,
            onGroupExpansionChanged: onGroupExpansionChanged,
          ),
          child: Column(
            children: [
              DashboardTopbar(
                height: config.topbarHeight,
                leading:
                    topbarLeading ??
                    (onSidebarCollapsedChanged == null
                        ? null
                        : FButton.icon(
                            variant: FButtonVariant.ghost,
                            onPress: () =>
                                onSidebarCollapsedChanged!(!effectiveCollapsed),
                            child: Icon(
                              effectiveCollapsed
                                  ? FLucideIcons.panelLeftOpen
                                  : FLucideIcons.panelLeftClose,
                            ),
                          )),
                contextInfo: topbarContext,
                search: search,
                notifications: notifications,
                actions: [
                  if (navigation.items.isNotEmpty || navigation.groups.isNotEmpty)
                    _DashboardQuickNavigation(
                      navigation: navigation,
                      selectedNavigationId: selectedNavigationId,
                      onNavigationSelected: onNavigationSelected,
                    ),
                  ...?topbarActions,
                ],
                profile: profile,
                onProfileTap: onProfileTap,
                onProfileLogout: onProfileLogout,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(config.contentPadding ?? 28),
                  child: Align(
                    alignment: AlignmentDirectional.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: config.maxContentWidth ?? double.infinity,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (config.showBreadcrumbs && breadcrumbs.isNotEmpty)
                            _BreadcrumbRow(
                              breadcrumbs: breadcrumbs,
                              onTap: onBreadcrumbTap,
                            ),
                          if (pageHeader != null) ...[
                            const SizedBox(height: 12),
                            DashboardPageHeader(data: pageHeader!),
                            const SizedBox(height: 20),
                          ],
                          content ?? child,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardQuickNavigation extends StatelessWidget {
  const _DashboardQuickNavigation({
    required this.navigation,
    required this.selectedNavigationId,
    required this.onNavigationSelected,
  });

  final DashboardNavigationSection navigation;
  final String? selectedNavigationId;
  final ValueChanged<String> onNavigationSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    return FPopover(
      semanticsLabel: 'قائمة التنقل السريع',
      popoverAnchor: AlignmentDirectional.topEnd,
      childAnchor: AlignmentDirectional.bottomEnd,
      style: FPopoverStyleDelta.delta(
        decoration: DecorationDelta.value(
          BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.emeraldDeep.withValues(alpha: 0.17),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
        ),
        popoverPadding: EdgeInsetsGeometryDelta.value(EdgeInsets.zero),
      ),
      popoverBuilder: (context, controller) => SizedBox(
        width: 296,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 2, 4, 10),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.skyAccent.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        FLucideIcons.command,
                        size: 17,
                        color: colors.skyAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'التنقل السريع',
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.foreground,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'انتقل مباشرة إلى إحدى مساحات المنصة',
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: theme.colors.border),
              if (navigation.items.any(
                (item) => item.flattenedItems.any(
                  (entry) => entry.enabled && !entry.hasChildren,
                ),
              )) ...[
                const SizedBox(height: 9),
                for (final root in navigation.items)
                  for (final item in root.flattenedItems)
                    if (item.enabled && !item.hasChildren)
                      _QuickNavigationItem(
                        item: item,
                        selected: item.id == selectedNavigationId,
                        onPressed: () {
                          unawaited(controller.hide());
                          onNavigationSelected(item.id);
                        },
                      ),
              ],
              for (final group in navigation.groups) ...[
                const SizedBox(height: 9),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(5, 2, 5, 5),
                  child: Text(
                    group.label,
                    style: theme.typography.body.xs.copyWith(
                      color: colors.skyAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                for (final root in group.items)
                  for (final item in root.flattenedItems)
                    if (item.enabled && !item.hasChildren)
                      _QuickNavigationItem(
                        item: item,
                        selected: item.id == selectedNavigationId,
                        onPressed: () {
                          unawaited(controller.hide());
                          onNavigationSelected(item.id);
                        },
                      ),
              ],
            ],
          ),
        ),
      ),
      builder: (context, controller, child) => Tooltip(
        message: 'التنقل السريع',
        child: FTappable.static(
          key: const ValueKey<String>('dashboard-quick-navigation-trigger'),
          semanticsLabel: 'التنقل السريع',
          semanticsHint: 'فتح قائمة وجهات لوحة التحكم',
          onPress: () => unawaited(controller.toggle()),
          builder: (context, states, child) => AnimatedContainer(
            key: const ValueKey<String>(
              'dashboard-quick-navigation-trigger-surface',
            ),
            width: 42,
            height: 42,
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: states.contains(FTappableVariant.pressed)
                  ? colors.surfaceContainerHigh
                  : states.contains(FTappableVariant.hovered)
                      ? colors.surfaceContainer
                      : colors.surfaceContainerLow,
              border: Border.all(color: theme.colors.border),
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: child!,
          ),
          child: Icon(
            FLucideIcons.command,
            size: 18,
            color: colors.skyAccent,
          ),
        ),
      ),
    );
  }
}

class _QuickNavigationItem extends StatelessWidget {
  const _QuickNavigationItem({
    required this.item,
    required this.selected,
    required this.onPressed,
  });

  final DashboardNavigationItem item;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: SizedBox(
        width: 270,
        child: FTappable.static(
          key: ValueKey<String>('quick-navigation-item-${item.id}'),
          semanticsLabel: item.label,
          semanticsHint: 'الانتقال إلى ${item.label}',
          onPress: onPressed,
          builder: (context, states, child) => AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            padding: const EdgeInsetsDirectional.fromSTEB(8, 7, 10, 7),
            decoration: BoxDecoration(
              color: selected
                  ? colors.primary.withValues(alpha: 0.10)
                  : states.contains(FTappableVariant.hovered)
                      ? colors.surfaceContainerLow
                      : const Color(0x00000000),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? colors.primary.withValues(alpha: 0.22)
                    : states.contains(FTappableVariant.hovered)
                        ? colors.skyAccent.withValues(alpha: 0.16)
                        : const Color(0x00000000),
              ),
            ),
            child: child!,
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primary
                      : colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? colors.executiveGoldAccent.withValues(alpha: 0.32)
                        : theme.colors.border,
                  ),
                ),
                child: Icon(
                  item.selectedIcon ?? item.icon,
                  size: 17,
                  color: selected
                      ? colors.onPrimary
                      : theme.colors.mutedForeground,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.foreground,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  FLucideIcons.check,
                  size: 16,
                  color: colors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreadcrumbRow extends StatelessWidget {
  const _BreadcrumbRow({required this.breadcrumbs, this.onTap});

  final List<DashboardBreadcrumb> breadcrumbs;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 4,
    children: [
      for (var index = 0; index < breadcrumbs.length; index++) ...[
        if (index > 0)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child: Icon(FLucideIcons.chevronLeft, size: 14),
          ),
        if (breadcrumbs[index].enabled &&
            breadcrumbs[index].id != null &&
            onTap != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap!(breadcrumbs[index].id!),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: _BreadcrumbLabel(
                breadcrumb: breadcrumbs[index],
                isCurrent: index == breadcrumbs.length - 1,
              ),
            ),
          )
        else
          _BreadcrumbLabel(
            breadcrumb: breadcrumbs[index],
            isCurrent: index == breadcrumbs.length - 1,
          ),
      ],
    ],
  );
}

class _BreadcrumbLabel extends StatelessWidget {
  const _BreadcrumbLabel({required this.breadcrumb, required this.isCurrent});

  final DashboardBreadcrumb breadcrumb;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (breadcrumb.icon != null) ...[
          Icon(breadcrumb.icon, size: 14),
          const SizedBox(width: 4),
        ],
        Text(
          breadcrumb.label,
          style: theme.typography.body.xs.copyWith(
            color: isCurrent
                ? theme.colors.foreground
                : theme.colors.mutedForeground,
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
