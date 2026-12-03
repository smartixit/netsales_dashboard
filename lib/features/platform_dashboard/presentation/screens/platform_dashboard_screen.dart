import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/dashboard_layout.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/coordinators/platform_network_review_dialog_coordinator.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_overview_content.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_shell.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_skeleton.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_breadcrumbs.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_review_workbench.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_directory_content.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';

class PlatformDashboardScreen extends GetView<PlatformDashboardController> {
  const PlatformDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dialogs = Get.find<PlatformNetworkReviewDialogCoordinator>();
    final memberSecurityController =
        Get.find<PlatformNetworkMemberSecurityController>();

    return Obx(() {
      final isDirectoryOpen = controller.isNetworkDirectoryOpen.value;
      final isReviewOpen = controller.isNetworkReviewOpen.value;
      final directoryData = isDirectoryOpen
          ? controller.networkDirectoryController.viewData
          : null;
      final isNetworkDetails = isDirectoryOpen &&
          directoryData?.section == PlatformNetworkDirectorySection.details;
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: isDirectoryOpen
            ? 'networks-directory'
            : isReviewOpen
                ? 'network-review'
                : 'overview',
        isNetworkDetails: isNetworkDetails,
        isTrashView: directoryData?.isTrashView ?? false,
        networkName: directoryData?.selectedNetwork?.name,
      );
      final pageHeaderMetrics = <DashboardPageHeaderMetric>[];
      final pageHeaderActions = <Widget>[];
      var pageHeaderEyebrow = 'PLATFORM CONSOLE';

      if (isDirectoryOpen && !isNetworkDetails) {
        pageHeaderEyebrow = directoryData!.isTrashView
            ? 'PLATFORM NETWORK ARCHIVE'
            : 'PLATFORM ENTITY REGISTRY';
        pageHeaderMetrics.addAll([
          DashboardPageHeaderMetric(
            label: directoryData.isTrashView
                ? 'محذوفة في الصفحة'
                : 'المعروض في الصفحة',
            value: directoryData.currentPageCount.toString(),
            icon: directoryData.isTrashView
                ? Icons.delete_sweep_outlined
                : Icons.dns_rounded,
          ),
          if (!directoryData.isTrashView)
            DashboardPageHeaderMetric(
              label: 'نشطة في الصفحة',
              value: directoryData.activeOnPage.toString(),
              icon: Icons.verified_rounded,
            ),
          if (!directoryData.isTrashView)
            DashboardPageHeaderMetric(
              label: 'قيد المراجعة',
              value: directoryData.pendingOnPage.toString(),
              icon: Icons.pending_actions_rounded,
            ),
        ]);
        if (directoryData.canViewTrash) {
          final directoryCallbacks =
              controller.networkDirectoryController.viewCallbacks;
          pageHeaderActions.add(
            ForuiButton(
              size: .sm,
              variant: ForuiButtonVariant.outline,
              onPress: directoryData.isLoading
                  ? null
                  : directoryData.isTrashView
                      ? directoryCallbacks.onExitTrash
                      : directoryCallbacks.onOpenTrash,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    directoryData.isTrashView
                        ? Icons.arrow_back_rounded
                        : Icons.delete_sweep_outlined,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    directoryData.isTrashView
                        ? 'العودة إلى الدليل النشط'
                        : 'سلة المحذوفات',
                  ),
                ],
              ),
            ),
          );
        }
      } else if (isReviewOpen) {
        pageHeaderEyebrow = 'PLATFORM REVIEW WORKFLOW';
        pageHeaderMetrics.addAll([
          DashboardPageHeaderMetric(
            label: 'طلبات معلقة بالمنصة',
            value: controller.pendingNetworkCount.toString(),
            icon: Icons.pending_actions_rounded,
          ),
          DashboardPageHeaderMetric(
            label: 'المعروض في الصفحة',
            value: controller.networkReviewController.pendingNetworks.length
                .toString(),
            icon: Icons.inbox_outlined,
          ),
        ]);
        pageHeaderActions.addAll([
          ForuiButton(
            size: .sm,
            variant: ForuiButtonVariant.outline,
            onPress: controller.networkReviewController.isQueueLoading.value
                ? null
                : controller.networkReviewController.refreshQueue,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh_rounded, size: 16),
                SizedBox(width: 7),
                Text('تحديث قائمة الانتظار'),
              ],
            ),
          ),
          ForuiButton(
            size: .sm,
            variant: ForuiButtonVariant.ghost,
            onPress: controller.closeNetworkReview,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.dashboard_outlined, size: 16),
                SizedBox(width: 7),
                Text('العودة للوحة التحكم'),
              ],
            ),
          ),
        ]);
      } else if (isNetworkDetails) {
        pageHeaderEyebrow = 'PLATFORM NETWORK DOSSIER';
      }

      return PlatformDashboardShell(
        sidebarCollapsed: controller.sidebarCollapsed.value,
        onSidebarCollapsedChanged: controller.setSidebarCollapsed,
        onLogout: controller.logout,
        selectedNavigationId: isDirectoryOpen
            ? 'networks-directory'
            : isReviewOpen
                ? 'network-review'
                : 'overview',
        pageTitle: isDirectoryOpen
            ? directoryData!.isTrashView
                ? 'سلة الشبكات المحذوفة'
                : directoryData.section == PlatformNetworkDirectorySection.directory
                    ? 'دليل الشبكات'
                    : 'ملف الشبكة'
            : isReviewOpen
                ? 'مراجعة الشبكات'
                : 'لوحة تحكم المنصة',
        pageDescription: isNetworkDetails
            ? 'ملف الشبكة وإدارتها وعلاقاتها التشغيلية وسجل قراراتها'
            : isDirectoryOpen
                ? directoryData!.isTrashView
                    ? 'إدارة الشبكات المحذوفة مؤقتاً واستعادتها دون تغيير حالتها التشغيلية'
                    : 'سجل الكيانات وروابطها التشغيلية وقراراتها المسجلة'
                : isReviewOpen
                    ? 'مراجعة ملفات التسجيل واتخاذ قرارات الاعتماد أو الرفض وفق صلاحيات المنصة'
                    : 'ملخص الأداء والعمليات الفعلية في NetSales',
        showNetworkManagement: controller.canViewNetworkManagement,
        onOverviewSelected: controller.navigateToOverview,
        onNetworkDirectorySelected: controller.navigateToNetworkDirectory,
        onNetworkReviewSelected: controller.navigateToNetworkReview,
        pageHeaderEyebrow: pageHeaderEyebrow,
        showPageHeader: !isNetworkDetails,
        pageHeaderMetrics: pageHeaderMetrics,
        pageHeaderActions: pageHeaderActions,
        breadcrumbs: breadcrumbs,
        onBreadcrumbTap: (id) {
          if (id == 'overview') {
            controller.navigateToOverview();
          } else if (id == 'networks-directory') {
            controller.networkDirectoryController.backToDirectory();
            controller.navigateToNetworkDirectory();
          }
        },
        isLoggingOut: controller.isLoggingOut.value,
        child: isDirectoryOpen
            ? PlatformNetworkDirectoryContent(
                data: directoryData!,
                callbacks: controller.networkDirectoryController.viewCallbacks,
                memberSecurityController: memberSecurityController,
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
                : isReviewOpen
                    ? PlatformNetworkReviewWorkbench(
                        source: controller.networkReviewController.gridSource,
                        networks: controller.networkReviewController.pendingNetworks
                            .toList(growable: false),
                        selectedNetwork: controller.networkReviewController
                            .selectedNetwork.value,
                        searchQuery: controller.networkReviewController
                            .searchQuery.value,
                        searchController: controller.networkReviewController
                            .searchController,
                        onSearchChanged: controller.updateQueueSearch,
                        onToggleColumnVisibility: controller.networkReviewController.toggleGridColumnVisibility,
                        onColumnsReordered: controller.networkReviewController.commitGridColumnLayout,
                        onSortRequested: controller.networkReviewController.onGridSortRequested,
                        onFilterRequested: controller.networkReviewController.onGridFilterRequested,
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
                        onApproveTrialRequested:
                            dialogs.showTrialApproval,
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
                        activityTotalCount:
                            controller.overview.value?.recentActivity.length ?? 0,
                        activityModuleCount: controller.activityModuleCount,
                        activitySearchController:
                            controller.activitySearchController,
                        activitySearchQuery:
                            controller.activitySearchQuery.value,
                        onActivitySearchChanged: controller.searchActivities,
                        onClearActivitySearch: controller.clearActivitySearch,
                        selectedActivity: controller.selectedActivity.value,
                        onActivitySelected: controller.selectActivity,
                        onClearActivitySelection:
                            controller.clearSelectedActivity,
                        canReviewNetworks: controller.canReviewNetworks,
                        onOpenNetworkReview:
                            controller.navigateToNetworkReview,
                        trendChartDefinition:
                            controller.trendChartDefinition,
                        trendChartController:
                            controller.trendChartController,
                        availableTrendMetrics:
                            controller.availableTrendMetrics,
                        selectedTrendMetric:
                            controller.effectiveTrendMetric,
                        onTrendMetricChanged: controller.selectTrendMetric,
                        latestTrendPoint: controller.latestTrendPoint,
                        peakTrendPoint: controller.peakTrendPoint,
                        selectedTrendPoint:
                            controller.selectedTrendPoint.value,
                        onTrendPointTap: controller.selectTrendPoint,
                        onClearSelectedTrendPoint:
                            controller.clearSelectedTrendPoint,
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
                        selectedDistributionPoint:
                            controller.selectedDistributionPoint.value,
                        onDistributionPointTap:
                            controller.selectDistributionPoint,
                        onClearSelectedDistributionPoint:
                            controller.clearSelectedDistributionPoint,
                      ),
      );
    });
  }
}
