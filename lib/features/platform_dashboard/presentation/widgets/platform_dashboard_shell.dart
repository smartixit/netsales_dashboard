import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_theme_toggle_button.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/dashboard_layout.dart';
import 'package:netsales_dashboard/widgets/images/custom_brand_logo.dart';

class PlatformDashboardShell extends StatelessWidget {
  const PlatformDashboardShell({
    super.key,
    required this.child,
    required this.onLogout,
    required this.onOverviewSelected,
    required this.onNetworkDirectorySelected,
    required this.onNetworkReviewSelected,
    required this.selectedNavigationId,
    required this.pageTitle,
    required this.pageDescription,
    required this.showNetworkManagement,
    this.isLoggingOut = false,
    this.sidebarCollapsed,
    this.onSidebarCollapsedChanged,
  });

  final Widget child;
  final VoidCallback onLogout;
  final VoidCallback onOverviewSelected;
  final VoidCallback onNetworkDirectorySelected;
  final VoidCallback onNetworkReviewSelected;
  final String selectedNavigationId;
  final String pageTitle;
  final String pageDescription;
  final bool showNetworkManagement;
  final bool isLoggingOut;
  final bool? sidebarCollapsed;
  final ValueChanged<bool>? onSidebarCollapsedChanged;

  @override
  Widget build(BuildContext context) {
    final user = SessionService.to.currentUser;
    final theme = FBuildContext(context).theme;

    return DashboardShell(
      config: const DashboardLayoutConfig(
        expandedSidebarWidth: 264,
        collapsedSidebarWidth: 76,
        topbarHeight: 66,
        contentPadding: 28,
        mobileBreakpoint: 900,
        showBreadcrumbs: true,
      ),
      navigation: DashboardNavigationSection(
        groups: showNetworkManagement
            ? const [
                DashboardNavigationGroup(
                  id: 'entity-management',
                  label: 'إدارة الكيانات',
                  icon: FLucideIcons.layers3,
                  items: [
                    DashboardNavigationItem(
                      id: 'networks-directory',
                      label: 'الشبكات',
                      icon: FLucideIcons.network,
                    ),
                    DashboardNavigationItem(
                      id: 'network-review',
                      label: 'مراجعة الشبكات',
                      icon: FLucideIcons.clipboardCheck,
                    ),
                  ],
                ),
              ]
            : const [],
        items: const [
          DashboardNavigationItem(
            id: 'overview',
            label: 'لوحة التحكم',
            icon: FLucideIcons.layoutDashboard,
          ),
        ],
      ),
      selectedNavigationId: selectedNavigationId,
      sidebarCollapsed: sidebarCollapsed,
      onSidebarCollapsedChanged: onSidebarCollapsedChanged,
      onNavigationSelected: (id) {
        if (id == 'overview') onOverviewSelected();
        if (id == 'networks-directory') onNetworkDirectorySelected();
        if (id == 'network-review') onNetworkReviewSelected();
      },
      sidebarHeader: LayoutBuilder(
        builder: (context, constraints) {
          const logo = CustomBrandLogo.sm();
          if (constraints.maxWidth < 150) {
            return Center(child: logo);
          }

          return Container(
            padding: const EdgeInsetsDirectional.fromSTEB(9, 9, 12, 9),
            decoration: BoxDecoration(
              color: theme.colors.card,
              border: Border.all(color: theme.colors.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                logo,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'NetSales',
                        style: theme.typography.body.md.copyWith(
                          color: theme.colors.foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'إدارة المنصة',
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      sidebarFooter: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 150) {
            return FButton.icon(
              variant: FButtonVariant.ghost,
              onPress: isLoggingOut ? null : onLogout,
              child: const Icon(FLucideIcons.logOut),
            );
          }

          return FButton(
            variant: FButtonVariant.ghost,
            onPress: isLoggingOut ? null : onLogout,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: theme.colors.muted,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    FLucideIcons.logOut,
                    size: 17,
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'تسجيل الخروج',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'إنهاء جلسة المنصة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      topbarActions: const [CustomThemeToggleButton()],
      profile: DashboardUserProfile(
        name: user?.userFullName ?? 'مستخدم المنصة',
        subtitle: user?.role?.roleName ?? 'حساب إداري',
        initials: user == null || user.userFullName.isEmpty
            ? null
            : user.userFullName.substring(0, 1),
      ),
      breadcrumbs: const [
        DashboardBreadcrumb(label: 'الرئيسية', id: 'overview'),
        DashboardBreadcrumb(label: 'لوحة التحكم'),
      ],
      pageHeader: DashboardPageHeaderData(
        title: pageTitle,
        description: pageDescription,
        icon: FLucideIcons.layoutDashboard,
      ),
      child: child,
    );
  }
}
