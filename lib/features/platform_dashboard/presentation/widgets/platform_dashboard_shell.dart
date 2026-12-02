import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';
import 'package:netsales_dashboard/core/services/theme_service.dart';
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
    this.onPosDirectorySelected,
    required this.selectedNavigationId,
    required this.pageTitle,
    required this.pageDescription,
    required this.showNetworkManagement,
    this.showPosManagement = false,
    this.isLoggingOut = false,
    this.sidebarCollapsed,
    this.onSidebarCollapsedChanged,
  });

  final Widget child;
  final VoidCallback onLogout;
  final VoidCallback onOverviewSelected;
  final VoidCallback onNetworkDirectorySelected;
  final VoidCallback onNetworkReviewSelected;
  final VoidCallback? onPosDirectorySelected;
  final String selectedNavigationId;
  final String pageTitle;
  final String pageDescription;
  final bool showNetworkManagement;
  final bool showPosManagement;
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
        groups: showNetworkManagement || showPosManagement
            ? [
                DashboardNavigationGroup(
                  id: 'entity-management',
                  label: 'إدارة الكيانات',
                  items: [
                    if (showNetworkManagement)
                      const DashboardNavigationItem(
                        id: 'networks-directory',
                        label: 'الشبكات',
                        icon: FLucideIcons.network,
                      ),
                    if (showNetworkManagement)
                      const DashboardNavigationItem(
                        id: 'network-review',
                        label: 'مراجعة الشبكات',
                        icon: FLucideIcons.clipboardCheck,
                      ),
                    if (showPosManagement)
                      const DashboardNavigationItem(
                        id: 'pos-directory',
                        label: 'نقاط البيع',
                        icon: FLucideIcons.store,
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
        if (id == 'pos-directory') onPosDirectorySelected?.call();
      },
      sidebarHeader: LayoutBuilder(
        builder: (context, constraints) {
          const logo = CustomBrandLogo.sm();
          if (constraints.maxWidth < 150) return logo;
          return Row(children: [
            logo,
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NetSales', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 3),
                Text('إدارة المنصة', style: TextStyle(fontSize: 11)),
              ],
            ),
          ]);
        },
      ),
      sidebarFooter: LayoutBuilder(
        builder: (context, constraints) {
          final avatar = Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colors.muted,
            ),
            alignment: Alignment.center,
            child: Text(
              user == null || user.userFullName.isEmpty
                  ? 'م'
                  : user.userFullName.substring(0, 1),
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          );
          final logout = FButton.icon(
            variant: FButtonVariant.ghost,
            onPress: isLoggingOut ? null : onLogout,
            child: const Icon(FLucideIcons.logOut),
          );
          if (constraints.maxWidth < 150) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [avatar, const SizedBox(height: 8), logout],
            );
          }
          return Row(children: [
            avatar,
            const SizedBox(width: 9),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.userFullName ?? 'مستخدم المنصة',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user?.role?.roleName ?? 'حساب إداري',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            )),
            logout,
          ]);
        },
      ),
      topbarActions: [
        FButton.icon(
          variant: FButtonVariant.ghost,
          onPress: ThemeService.to.toggleTheme,
          child: Icon(
            ThemeService.to.isDarkMode ? FLucideIcons.sun : FLucideIcons.moon,
          ),
        ),
      ],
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
