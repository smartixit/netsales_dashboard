import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';
import 'package:netsales_dashboard/core/services/theme_service.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/dashboard_layout.dart';

class PlatformDashboardShell extends StatelessWidget {
  const PlatformDashboardShell({
    super.key,
    required this.child,
    this.sidebarCollapsed,
    this.onSidebarCollapsedChanged,
  });

  final Widget child;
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
        items: const [
          DashboardNavigationItem(
            id: 'overview',
            label: 'لوحة التحكم',
            icon: FLucideIcons.layoutDashboard,
          ),
        ],
        groups: [
          DashboardNavigationGroup(
            id: 'management',
            label: 'إدارة المنصة',
            items: [
              DashboardNavigationItem(
                id: 'users',
                label: 'المستخدمون',
                icon: FLucideIcons.users,
                enabled: false,
              ),
              DashboardNavigationItem(
                id: 'networks',
                label: 'الشبكات',
                icon: FLucideIcons.network,
                enabled: false,
              ),
              DashboardNavigationItem(
                id: 'pos',
                label: 'نقاط البيع',
                icon: FLucideIcons.store,
                enabled: false,
              ),
              DashboardNavigationItem(
                id: 'billing',
                label: 'الاشتراكات والفوترة',
                icon: FLucideIcons.creditCard,
                enabled: false,
              ),
            ],
          ),
          DashboardNavigationGroup(
            id: 'operations',
            label: 'التشغيل والحوكمة',
            items: [
              DashboardNavigationItem(
                id: 'support',
                label: 'الدعم الفني',
                icon: FLucideIcons.headset,
                enabled: false,
              ),
              DashboardNavigationItem(
                id: 'audit',
                label: 'الأمان وسجل التدقيق',
                icon: FLucideIcons.shieldCheck,
                enabled: false,
              ),
              DashboardNavigationItem(
                id: 'settings',
                label: 'إعدادات المنصة',
                icon: FLucideIcons.settings,
                enabled: false,
              ),
            ],
          ),
        ],
      ),
      selectedNavigationId: 'overview',
      sidebarCollapsed: sidebarCollapsed,
      onSidebarCollapsedChanged: onSidebarCollapsedChanged,
      onNavigationSelected: (id) {
        if (id == 'overview') {
          Get.offNamed<void>(AppRoutes.platformDashboard);
        }
      },
      sidebarHeader: LayoutBuilder(
        builder: (context, constraints) {
          final logo = Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: theme.colors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              'N',
              style: theme.typography.body.lg.copyWith(
                color: theme.colors.primaryForeground,
                fontWeight: FontWeight.w800,
              ),
            ),
          );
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
            onPress: () async {
              await SessionService.to.terminateSession();
              await Get.offAllNamed<void>(AppRoutes.login);
            },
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
      notifications: FButton.icon(
        variant: FButtonVariant.ghost,
        onPress: null,
        child: const Icon(FLucideIcons.bell),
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
      pageHeader: const DashboardPageHeaderData(
        title: 'لوحة تحكم المنصة',
        description: 'ملخص الأداء والعمليات الفعلية في NetSales',
        icon: FLucideIcons.layoutDashboard,
      ),
      child: child,
    );
  }
}
