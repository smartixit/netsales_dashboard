import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_overview_content.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_shell.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_skeleton.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';

class PlatformDashboardScreen extends GetView<PlatformDashboardController> {
  const PlatformDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final data = controller.overview.value;
    if (data == null && controller.isLoading.value) {
      return PlatformDashboardShell(
        sidebarCollapsed: controller.sidebarCollapsed.value,
        onSidebarCollapsedChanged: controller.setSidebarCollapsed,
        onLogout: controller.logout,
        onOverviewSelected: controller.refreshOverview,
        isLoggingOut: controller.isLoggingOut.value,
        child: const PlatformDashboardSkeleton(),
      );
    }
    if (data == null && controller.errorMessage.value != null) {
      return PlatformDashboardShell(
        sidebarCollapsed: controller.sidebarCollapsed.value,
        onSidebarCollapsedChanged: controller.setSidebarCollapsed,
        onLogout: controller.logout,
        onOverviewSelected: controller.refreshOverview,
        isLoggingOut: controller.isLoggingOut.value,
        child: Center(
          child: CustomStateView.error(
            title: 'تعذر تحميل لوحة المنصة',
            subtitle: controller.errorMessage.value,
            onAction: controller.refreshOverview,
          ),
        ),
      );
    }
    return PlatformDashboardShell(
      sidebarCollapsed: controller.sidebarCollapsed.value,
      onSidebarCollapsedChanged: controller.setSidebarCollapsed,
      onLogout: controller.logout,
      onOverviewSelected: controller.refreshOverview,
      isLoggingOut: controller.isLoggingOut.value,
      child: PlatformDashboardOverviewContent(
        overview: data,
        entityMetrics: controller.entityMetricCards,
        financialMetrics: controller.financialMetricCards,
        periodOptions: controller.periodOptions,
        attention: controller.attentionCards,
        selectedPeriod: controller.selectedPeriod.value,
        isRefreshing: controller.isRefreshing.value,
        errorMessage: controller.errorMessage.value,
        onPeriodChanged: controller.selectPeriod,
        onRefresh: controller.refreshOverview,
        activitySource: controller.activitySource,
      ),
    );
  });
}
