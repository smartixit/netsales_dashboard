import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_review_controller.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_approval_dialog.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_reject_dialog.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_subscription_purchase_dialog.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_trial_approval_dialog.dart';

class PlatformNetworkReviewDialogCoordinator {
  const PlatformNetworkReviewDialogCoordinator(this._dashboard);

  final PlatformDashboardController _dashboard;

  PlatformNetworkReviewController get _review =>
      _dashboard.networkReviewController;

  PlatformNetworkCommercialController get _commercial =>
      _review.commercialController;

  Future<void> showSubscriptionPurchase() async {
    final context = Get.context;
    final network = _review.selectedNetwork.value;
    if (context == null || network == null) return;

    await showFDialog<void>(
      context: context,
      builder: (dialogContext, _, animation) => ForuiDialog(
        animation: animation,
        builder: (dialogContext, _) => PlatformSubscriptionPurchaseDialog(
          networkName: network.name,
          accountLabel: _commercial.selectedAccountLabel,
          planLabel: _commercial.selectedPlanLabel,
          priceLabel: _commercial.selectedPriceLabel,
          policySummary: _commercial.hasTrialPolicy
              ? '${_commercial.trialDurationLabel}. ${_commercial.trialStartTriggerLabel} ${_commercial.trialManualApprovalLabel} ${_commercial.trialEndBehaviorLabel}'
              : 'لا توجد تجربة تنطبق على هذا السعر. سينشئ محرك Billing الاشتراك والفاتورة وفق القواعد المنشورة.',
          onCancel: () => Navigator.of(dialogContext).pop(),
          onConfirm: () => _executeAndClose(
            dialogContext,
            _commercial.createSubscription,
            () => _commercial.operationError.value == null,
          ),
        ),
      ),
    );
  }

  Future<void> showTrialApproval(int subscriptionId) async {
    final context = Get.context;
    if (context == null) return;

    await showFDialog<void>(
      context: context,
      builder: (dialogContext, _, animation) => ForuiDialog(
        animation: animation,
        builder: (dialogContext, _) => PlatformTrialApprovalDialog(
          planName: _commercial.trialApprovalPlanName(subscriptionId),
          impactSummary: _commercial.trialApprovalImpactLabel(subscriptionId),
          onCancel: () => Navigator.of(dialogContext).pop(),
          onConfirm: () => _executeAndClose(
            dialogContext,
            () => _commercial.approveTrialForSubscription(subscriptionId),
            () => _commercial.operationError.value == null,
          ),
        ),
      ),
    );
  }

  Future<void> showApproval() async {
    final context = Get.context;
    if (context == null) return;

    await showFDialog<void>(
      context: context,
      builder: (dialogContext, _, animation) => ForuiDialog(
        animation: animation,
        builder: (dialogContext, _) => PlatformNetworkApprovalDialog(
          onCancel: () => Navigator.of(dialogContext).pop(),
          onConfirm: () => _executeAndClose(
            dialogContext,
            _review.approveSelectedNetwork,
            () => _review.operationError.value == null,
          ),
        ),
      ),
    );
  }

  Future<void> showRejection() async {
    final context = Get.context;
    if (context == null) return;

    await showFDialog<void>(
      context: context,
      builder: (dialogContext, _, animation) => ForuiDialog(
        animation: animation,
        builder: (dialogContext, _) => Obx(
          () => PlatformNetworkRejectDialog(
            reasonController: _review.rejectionReasonController,
            canSubmit: _review.canSubmitRejection,
            onReasonChanged: (value) =>
                _review.updateRejectionReason(value.text),
            onCancel: () => Navigator.of(dialogContext).pop(),
            onConfirm: () => _executeAndClose(
              dialogContext,
              _review.rejectSelectedNetwork,
              () => _review.operationError.value == null,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _executeAndClose(
    BuildContext dialogContext,
    Future<void> Function() operation,
    bool Function() succeeded,
  ) async {
    final navigator = Navigator.of(dialogContext);
    final route = ModalRoute.of(dialogContext);

    await operation();
    if (!succeeded()) return;

    unawaited(_dashboard.refreshOverview());
    if (route?.isCurrent == true && navigator.mounted) {
      navigator.pop();
    }
  }
}
