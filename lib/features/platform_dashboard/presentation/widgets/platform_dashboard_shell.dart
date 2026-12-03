import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/features/platform_notifications/presentation/controllers/platform_notification_controller.dart';
import 'package:netsales_dashboard/features/platform_notifications/presentation/widgets/platform_notifications_button.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_theme_toggle_button.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/dashboard_layout.dart';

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
    this.breadcrumbs = const [],
    this.onBreadcrumbTap,
    this.pageHeaderEyebrow = 'PLATFORM CONSOLE',
    this.pageHeaderIcon,
    this.pageHeaderMetrics = const [],
    this.pageHeaderActions = const [],
    this.showPageHeader = true,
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
  final List<DashboardBreadcrumb> breadcrumbs;
  final ValueChanged<String>? onBreadcrumbTap;
  final String pageHeaderEyebrow;
  final IconData? pageHeaderIcon;
  final List<DashboardPageHeaderMetric> pageHeaderMetrics;
  final List<Widget> pageHeaderActions;
  final bool showPageHeader;
  final bool isLoggingOut;
  final bool? sidebarCollapsed;
  final ValueChanged<bool>? onSidebarCollapsedChanged;

  @override
  Widget build(BuildContext context) {
    final user = SessionService.to.currentUser;
    final notificationsController = Get.find<PlatformNotificationController>();
    final theme = FBuildContext(context).theme;
    final effectiveHeaderIcon = pageHeaderIcon ?? switch (selectedNavigationId) {
      'networks-directory' => FLucideIcons.network,
      'network-review' => FLucideIcons.clipboardCheck,
      _ => FLucideIcons.layoutDashboard,
    };

    return DashboardShell(
      config: const DashboardLayoutConfig(
        expandedSidebarWidth: 276,
        collapsedSidebarWidth: 76,
        topbarHeight: 72,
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
          final colors = context.colors;
          if (constraints.maxWidth < 150) {
            return Center(child: _PlatformBrandMark(size: 46));
          }

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: colors.emeraldDeep.withValues(alpha: 0.24),
                  blurRadius: 24,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  gradient: colors.executiveHeroGradient,
                  border: Border.all(
                    color: colors.executiveGoldAccent.withValues(alpha: 0.32),
                  ),
                ),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      top: 0,
                      end: 13,
                      child: Container(
                        width: 48,
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.executiveGoldAccent,
                              colors.executiveGoldAccent.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: -42,
                      end: -36,
                      child: Container(
                        width: 116,
                        height: 116,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFFFFF).withValues(
                            alpha: 0.045,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        11,
                        12,
                        13,
                        12,
                      ),
                      child: Row(
                        children: [
                          const _PlatformBrandMark(size: 50),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'NetSales',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.typography.body.md.copyWith(
                                    color: const Color(0xFFFFFFFF),
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'PLATFORM CONSOLE',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.typography.body.xs.copyWith(
                                    color: colors.executiveGoldAccent,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.95,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      sidebarFooter: LayoutBuilder(
        builder: (context, constraints) {
          final divider = Container(
            height: 1,
            width: constraints.maxWidth,
            color: theme.colors.border.withValues(alpha: 0.82),
          );

          if (constraints.maxWidth < 150) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                divider,
                const SizedBox(height: 10),
                FButton.icon(
                  variant: FButtonVariant.ghost,
                  onPress: isLoggingOut ? null : onLogout,
                  child: const Icon(FLucideIcons.logOut),
                ),
              ],
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              divider,
              const SizedBox(height: 9),
              SizedBox(
                width: constraints.maxWidth,
                child: FButton(
                  variant: FButtonVariant.ghost,
                  onPress: isLoggingOut ? null : onLogout,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          color: theme.colors.destructive.withValues(
                            alpha: 0.09,
                          ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: theme.colors.destructive.withValues(
                              alpha: 0.14,
                            ),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          FLucideIcons.logOut,
                          size: 17,
                          color: theme.colors.destructive,
                        ),
                      ),
                      const SizedBox(width: 11),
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
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'إنهاء الجلسة الإدارية',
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
                ),
              ),
            ],
          );
        },
      ),
      topbarContext: const _PlatformTopbarContext(),
      notifications: notificationsController.canViewNotifications
          ? PlatformNotificationsButton(controller: notificationsController)
          : null,
      topbarActions: const [CustomThemeToggleButton()],
      profile: DashboardUserProfile(
        name: user?.userFullName ?? 'مستخدم المنصة',
        subtitle: user?.role?.roleName ?? 'حساب إداري',
        initials: user == null || user.userFullName.isEmpty
            ? null
            : user.userFullName.substring(0, 1),
        avatarUrl: user?.userProfileLogo,
        email: user?.userEmail,
        phoneNumber: user?.userPhoneNumber,
        accountStatus: user?.statusLabel,
        isActive: user?.isActive,
        twoFactorEnabled: user?.user2faEnabled,
      ),
      onProfileLogout: isLoggingOut ? null : onLogout,
      breadcrumbs: breadcrumbs,
      onBreadcrumbTap: onBreadcrumbTap,
      pageHeader: showPageHeader
          ? DashboardPageHeaderData(
              title: pageTitle,
              description: pageDescription,
              eyebrow: pageHeaderEyebrow,
              icon: effectiveHeaderIcon,
              metrics: pageHeaderMetrics,
              actions: pageHeaderActions,
            )
          : null,
      child: child,
    );
  }
}

class _PlatformBrandMark extends StatelessWidget {
  const _PlatformBrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.executiveGoldAccent.withValues(alpha: 0.78),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.emeraldDeep.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/brand_icon.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          FLucideIcons.network,
          color: colors.primary,
          size: size * 0.56,
        ),
      ),
    );
  }
}

class _PlatformTopbarContext extends StatelessWidget {
  const _PlatformTopbarContext();

  @override
  Widget build(BuildContext context) {
    final theme = FBuildContext(context).theme;
    final colors = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.skyAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colors.skyAccent.withValues(alpha: 0.24),
            ),
          ),
          child: Icon(
            FLucideIcons.shieldCheck,
            size: 18,
            color: colors.skyAccent,
          ),
        ),
        const SizedBox(width: 11),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'مركز إدارة المنصة',
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'PLATFORM WORKSPACE',
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
