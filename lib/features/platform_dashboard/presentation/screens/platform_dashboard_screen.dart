import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/coordinators/platform_network_review_dialog_coordinator.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_overview_content.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_shell.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_skeleton.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_review_workbench.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_directory_content.dart';

class PlatformDashboardScreen extends GetView<PlatformDashboardController> {
  const PlatformDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dialogs = Get.find<PlatformNetworkReviewDialogCoordinator>();

    return Obx(
      () => PlatformDashboardShell(
        sidebarCollapsed: controller.sidebarCollapsed.value,
        onSidebarCollapsedChanged: controller.setSidebarCollapsed,
        onLogout: controller.logout,
        selectedNavigationId: controller.isNetworkDirectoryOpen.value
            ? 'networks-directory'
            : controller.isNetworkReviewOpen.value
                ? 'network-review'
                : 'overview',
        pageTitle: controller.isNetworkDirectoryOpen.value
            ? controller.networkDirectoryController.viewData.section ==
                    PlatformNetworkDirectorySection.directory
                ? 'دليل الشبكات'
                : controller.networkDirectoryController.viewData.selectedNetwork?.name ??
                    'تفاصيل الشبكة'
            : controller.isNetworkReviewOpen.value
                ? 'مراجعة الشبكات'
                : 'لوحة تحكم المنصة',
        pageDescription: controller.isNetworkDirectoryOpen.value
            ? 'إدارة الكيانات على مستوى المنصة'
            : controller.isNetworkReviewOpen.value
                ? 'مراجعة طلبات تسجيل الشبكات واعتمادها وفق الصلاحيات'
                : 'ملخص الأداء والعمليات الفعلية في NetSales',
        showNetworkManagement: controller.canViewNetworkManagement,
        onOverviewSelected: controller.navigateToOverview,
        onNetworkDirectorySelected: controller.navigateToNetworkDirectory,
        onNetworkReviewSelected: controller.navigateToNetworkReview,
        isLoggingOut: controller.isLoggingOut.value,
        child: controller.isNetworkDirectoryOpen.value
            ? PlatformNetworkDirectoryContent(
                data: controller.networkDirectoryController.viewData,
                callbacks: controller.networkDirectoryController.viewCallbacks,
              )
            : controller.overview.value == null &&
                controller.isLoading.value
            ? const PlatformDashboardSkeleton()
            : controller.overview.value == null &&
                    controller.errorMessage.value != null
                ? Center(
                    child: ForuiAlert(
                      variant: ForuiAlertVariant.destructive,
                      title: const Text('تعذر تحميل لوحة المنصة'),
                      subtitle: Text(controller.errorMessage.value!),
                    ),
                  )
                : controller.isNetworkReviewOpen.value
                    ? PlatformNetworkReviewWorkbench(
                        networks: controller.networkReviewController.pendingNetworks
                            .toList(growable: false),
                        selectedNetwork: controller.networkReviewController
                            .selectedNetwork.value,
                        searchQuery: controller.networkReviewController
                            .searchQuery.value,
                        onSearchChanged: controller.updateQueueSearch,
                        isQueueLoading: controller.networkReviewController
                            .isQueueLoading.value,
                        isDetailLoading: controller.networkReviewController
                            .isDetailLoading.value,
                        isProcessing: controller.networkReviewController
                            .isProcessing.value,
                        canApprove:
                            controller.networkReviewController.canApprove,
                        canReject:
                            controller.networkReviewController.canReject,
                        canViewBilling:
                            controller.networkReviewController.canViewBilling,
                        commercialController: controller
                            .networkReviewController.commercialController,
                        onCreateSubscriptionRequested:
                            dialogs.showSubscriptionPurchase,
                        onApproveTrialRequested: dialogs.showTrialApproval,
                        queueError: controller.networkReviewController
                            .errorMessage.value,
                        operationError: controller.networkReviewController
                            .operationError.value,
                        operationMessage: controller.networkReviewController
                            .operationMessage.value,
                        nextCursor: controller.networkReviewController
                            .nextCursor.value,
                        previousCursor: controller.networkReviewController
                            .previousCursor.value,
                        onClose: controller.closeNetworkReview,
                        onRefresh: controller.networkReviewController
                            .refreshQueue,
                        onNextPage: controller.networkReviewController
                            .goToNextPage,
                        onPreviousPage: controller.networkReviewController
                            .goToPreviousPage,
                        onSelectNetwork: controller.networkReviewController
                            .selectNetwork,
                        onApprove: dialogs.showApproval,
                        onReject: dialogs.showRejection,
                      )
                    : PlatformDashboardOverviewContent(
                        overview: controller.overview.value,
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
                        canReviewNetworks: controller.canReviewNetworks,
                        pendingNetworkCount: controller.pendingNetworkCount,
                        onOpenNetworkReview:
                            controller.navigateToNetworkReview,
                        trendChartDefinition:
                            controller.trendChartDefinition,
                        trendChartController:
                            controller.trendChartController,
                        showTrendDataTable:
                            controller.showTrendDataTable.value,
                        onToggleTrendDataTable:
                            controller.toggleTrendDataTable,
                        trendChartBoundaryKey:
                            controller.trendChartBoundaryKey,
                        onExportTrendPng:
                            controller.trendChartDefinition.hasData &&
                                    !controller.showTrendDataTable.value
                                ? controller.exportTrendPng
                                : null,
                        onExportTrendPdf:
                            controller.trendChartDefinition.hasData &&
                                    !controller.showTrendDataTable.value
                                ? controller.exportTrendPdf
                                : null,
                        onExportTrendCsv:
                            controller.trendChartDefinition.hasData
                                ? controller.exportTrendCsv
                                : null,
                        onShareTrendPng:
                            controller.trendChartDefinition.hasData &&
                                    !controller.showTrendDataTable.value
                                ? controller.shareTrendPng
                                : null,
                        onShareTrendPdf:
                            controller.trendChartDefinition.hasData &&
                                    !controller.showTrendDataTable.value
                                ? controller.shareTrendPdf
                                : null,
                        onShareTrendCsv:
                            controller.trendChartDefinition.hasData
                                ? controller.shareTrendCsv
                                : null,
                        chartExportMessage:
                            controller.chartExportMessage.value,
                        chartExportError: controller.chartExportError.value,
                        distributionDefinition:
                            controller.providerDistributionDefinition,
                        distributionChartController:
                            controller.distributionChartController,
                        showDistributionDataTable:
                            controller.showDistributionDataTable.value,
                        onToggleDistributionDataTable:
                            controller.toggleDistributionDataTable,
                      ),
      ),
    );
  }
}
