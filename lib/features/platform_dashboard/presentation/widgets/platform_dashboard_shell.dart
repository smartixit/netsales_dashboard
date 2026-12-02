import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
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
            return Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: colors.executiveGoldAccent.withValues(alpha: 0.34),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.emeraldDeep.withValues(alpha: 0.14),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const CustomBrandLogo.sm(),
            );
          }

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: colors.emeraldDeep.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Container(
                decoration: BoxDecoration(
                  gradient: colors.executiveHeroGradient,
                  border: Border.all(
                    color: colors.executiveGoldAccent.withValues(alpha: 0.25),
                  ),
                ),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      top: -36,
                      end: -24,
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFFFFF).withValues(
                            alpha: 0.055,
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 0,
                      end: 14,
                      child: Container(
                        width: 30,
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
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        10,
                        11,
                        12,
                        11,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFFFF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: colors.executiveGoldAccent.withValues(
                                  alpha: 0.42,
                                ),
                              ),
                            ),
                            child: const CustomBrandLogo.sm(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'NetSales',
                                  style: theme.typography.body.md.copyWith(
                                    color: const Color(0xFFFFFFFF),
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.25,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'إدارة المنصة',
                                  style: theme.typography.body.xs.copyWith(
                                    color: const Color(0xFFFFFFFF).withValues(
                                      alpha: 0.76,
                                    ),
                                    fontWeight: FontWeight.w500,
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
            color: theme.colors.border.withValues(alpha: 0.72),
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
                              alpha: 0.12,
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

class _PlatformTopbarContext extends StatelessWidget {
  const _PlatformTopbarContext();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colors.secondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colors.primary.withValues(alpha: 0.16),
            ),
          ),
          child: Icon(
            FLucideIcons.shieldCheck,
            size: 18,
            color: theme.colors.secondaryForeground,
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
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'PLATFORM WORKSPACE',
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
