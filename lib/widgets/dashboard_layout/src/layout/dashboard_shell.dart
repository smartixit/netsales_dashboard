import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';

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
                actions: topbarActions,
                profile: profile,
                onProfileTap: onProfileTap,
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
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => onTap!(breadcrumbs[index].id!),
            child: _BreadcrumbLabel(
              breadcrumb: breadcrumbs[index],
              isCurrent: index == breadcrumbs.length - 1,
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
