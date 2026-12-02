import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_overview_content.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_shell.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_skeleton.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_approval_dialog.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_reject_dialog.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_review_workbench.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_subscription_purchase_dialog.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_trial_approval_dialog.dart';

class PlatformDashboardScreen extends GetView<PlatformDashboardController> {
  const PlatformDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.overview.value == null && controller.isLoading.value) {
      return PlatformDashboardShell(
        sidebarCollapsed: controller.sidebarCollapsed.value,
        onSidebarCollapsedChanged: controller.setSidebarCollapsed,
        onLogout: controller.logout,
        onOverviewSelected: controller.refreshOverview,
        isLoggingOut: controller.isLoggingOut.value,
        child: const PlatformDashboardSkeleton(),
      );
    }
    if (controller.overview.value == null &&
        controller.errorMessage.value != null) {
      return PlatformDashboardShell(
        sidebarCollapsed: controller.sidebarCollapsed.value,
        onSidebarCollapsedChanged: controller.setSidebarCollapsed,
        onLogout: controller.logout,
        onOverviewSelected: controller.refreshOverview,
        isLoggingOut: controller.isLoggingOut.value,
        child: Center(
          child: ForuiAlert(
            variant: ForuiAlertVariant.destructive,
            title: const Text('تعذر تحميل لوحة المنصة'),
            subtitle: Text(controller.errorMessage.value!),
          ),
        ),
      );
    }
    if (controller.isNetworkReviewOpen.value) {
      return PlatformDashboardShell(
        sidebarCollapsed: controller.sidebarCollapsed.value,
        onSidebarCollapsedChanged: controller.setSidebarCollapsed,
        onLogout: controller.logout,
        onOverviewSelected: controller.closeNetworkReview,
        isLoggingOut: controller.isLoggingOut.value,
        child: PlatformNetworkReviewWorkbench(
          networks: controller.networkReviewController.pendingNetworks.toList(
            growable: false,
          ),
          selectedNetwork:
              controller.networkReviewController.selectedNetwork.value,
          searchQuery: controller.networkReviewController.searchQuery.value,
          onSearchChanged: (value) => controller.networkReviewController
              .updateSearchQuery(value.text),
          isQueueLoading:
              controller.networkReviewController.isQueueLoading.value,
          isDetailLoading:
              controller.networkReviewController.isDetailLoading.value,
          isProcessing:
              controller.networkReviewController.isProcessing.value,
          canApprove: controller.networkReviewController.canApprove,
          canReject: controller.networkReviewController.canReject,
          canViewBilling: controller.networkReviewController.canViewBilling,
          commercialController:
              controller.networkReviewController.commercialController,
          onCreateSubscriptionRequested: () => showFDialog<void>(
            context: context,
            builder: (dialogContext, _, animation) => ForuiDialog(
              animation: animation,
              builder: (dialogContext, _) => PlatformSubscriptionPurchaseDialog(
                networkName: controller.networkReviewController.selectedNetwork.value?.name ?? '—',
                accountLabel: controller.networkReviewController.commercialController.selectedAccountLabel,
                planLabel: controller.networkReviewController.commercialController.selectedPlanLabel,
                priceLabel: controller.networkReviewController.commercialController.selectedPriceLabel,
                policySummary: controller.networkReviewController.commercialController.hasTrialPolicy
                    ? '${controller.networkReviewController.commercialController.trialDurationLabel}. ${controller.networkReviewController.commercialController.trialStartTriggerLabel} ${controller.networkReviewController.commercialController.trialManualApprovalLabel} ${controller.networkReviewController.commercialController.trialEndBehaviorLabel}'
                    : 'لا توجد تجربة تنطبق على هذا السعر. سينشئ محرك Billing الاشتراك والفاتورة وفق القواعد المنشورة.',
                onCancel: () => Navigator.of(dialogContext).pop(),
                onConfirm: () async {
                  final navigator = Navigator.of(dialogContext);
                  final route = ModalRoute.of(dialogContext);
                  await controller.networkReviewController.commercialController.createSubscription();
                  if (controller.networkReviewController.commercialController.operationError.value == null) {
                    unawaited(controller.refreshOverview());
                    if (route?.isCurrent == true && navigator.mounted) {
                      navigator.pop();
                    }
                  }
                },
              ),
            ),
          ),
          onApproveTrialRequested: (subscriptionId) => showFDialog<void>(
            context: context,
            builder: (dialogContext, _, animation) => ForuiDialog(
              animation: animation,
              builder: (dialogContext, _) => PlatformTrialApprovalDialog(
                planName: controller.networkReviewController.commercialController.trialApprovalPlanName(subscriptionId),
                impactSummary: controller.networkReviewController.commercialController.trialApprovalImpactLabel(subscriptionId),
                onCancel: () => Navigator.of(dialogContext).pop(),
                onConfirm: () async {
                  final navigator = Navigator.of(dialogContext);
                  final route = ModalRoute.of(dialogContext);
                  await controller.networkReviewController.commercialController.approveTrialForSubscription(subscriptionId);
                  if (controller.networkReviewController.commercialController.operationError.value == null) {
                    unawaited(controller.refreshOverview());
                    if (route?.isCurrent == true && navigator.mounted) {
                      navigator.pop();
                    }
                  }
                },
              ),
            ),
          ),
          queueError: controller.networkReviewController.errorMessage.value,
          operationError:
              controller.networkReviewController.operationError.value,
          operationMessage:
              controller.networkReviewController.operationMessage.value,
          nextCursor: controller.networkReviewController.nextCursor.value,
          previousCursor:
              controller.networkReviewController.previousCursor.value,
          onClose: controller.closeNetworkReview,
          onRefresh: controller.networkReviewController.refreshQueue,
          onNextPage: controller.networkReviewController.goToNextPage,
          onPreviousPage: controller.networkReviewController.goToPreviousPage,
          onSelectNetwork: controller.networkReviewController.selectNetwork,
          onApprove: () => showFDialog<void>(
            context: context,
            builder: (dialogContext, _, animation) => ForuiDialog(
              animation: animation,
              builder: (dialogContext, _) => PlatformNetworkApprovalDialog(
                onCancel: () => Navigator.of(dialogContext).pop(),
                onConfirm: () async {
                  final navigator = Navigator.of(dialogContext);
                  final route = ModalRoute.of(dialogContext);
                  await controller.networkReviewController
                      .approveSelectedNetwork();
                  if (controller.networkReviewController.operationError.value ==
                      null) {
                    unawaited(controller.refreshOverview());
                    if (route?.isCurrent == true && navigator.mounted) {
                      navigator.pop();
                    }
                  }
                },
              ),
            ),
          ),
          onReject: () => showFDialog<void>(
            context: context,
            builder: (dialogContext, _, animation) => ForuiDialog(
              animation: animation,
              builder: (dialogContext, _) => Obx(
                () => PlatformNetworkRejectDialog(
                  reasonController: controller
                      .networkReviewController
                      .rejectionReasonController,
                  canSubmit:
                      controller.networkReviewController.canSubmitRejection,
                  onReasonChanged: (value) => controller
                      .networkReviewController
                      .updateRejectionReason(value.text),
                  onCancel: () => Navigator.of(dialogContext).pop(),
                  onConfirm: () async {
                    final navigator = Navigator.of(dialogContext);
                    final route = ModalRoute.of(dialogContext);
                    await controller.networkReviewController
                        .rejectSelectedNetwork();
                    if (controller.networkReviewController.operationError
                            .value ==
                        null) {
                      unawaited(controller.refreshOverview());
                      if (route?.isCurrent == true && navigator.mounted) {
                        navigator.pop();
                      }
                    }
                  },
                ),
              ),
            ),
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
        onOpenNetworkReview: controller.openNetworkReview,
        trendChartDefinition: controller.trendChartDefinition,
        trendChartController: controller.trendChartController,
        showTrendDataTable: controller.showTrendDataTable.value,
        onToggleTrendDataTable: controller.toggleTrendDataTable,
        trendChartBoundaryKey: controller.trendChartBoundaryKey,
        onExportTrendPng: controller.trendChartDefinition.hasData &&
                !controller.showTrendDataTable.value
            ? controller.exportTrendPng
            : null,
        onExportTrendPdf: controller.trendChartDefinition.hasData &&
                !controller.showTrendDataTable.value
            ? controller.exportTrendPdf
            : null,
        onExportTrendCsv: controller.trendChartDefinition.hasData
            ? controller.exportTrendCsv
            : null,
        onShareTrendPng: controller.trendChartDefinition.hasData &&
                !controller.showTrendDataTable.value
            ? controller.shareTrendPng
            : null,
        onShareTrendPdf: controller.trendChartDefinition.hasData &&
                !controller.showTrendDataTable.value
            ? controller.shareTrendPdf
            : null,
        onShareTrendCsv: controller.trendChartDefinition.hasData
            ? controller.shareTrendCsv
            : null,
        chartExportMessage: controller.chartExportMessage.value,
        chartExportError: controller.chartExportError.value,
        distributionDefinition: controller.providerDistributionDefinition,
        distributionChartController: controller.distributionChartController,
        showDistributionDataTable:
            controller.showDistributionDataTable.value,
        onToggleDistributionDataTable:
            controller.toggleDistributionDataTable,
      ),
    );
  });
}
