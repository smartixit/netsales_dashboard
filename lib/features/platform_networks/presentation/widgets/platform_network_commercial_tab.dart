import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_network_billing_account_section.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_network_plan_price_section.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_network_purchase_result_section.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_network_subscriptions_section.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_network_trial_preview_section.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/widgets/platform_network_financial_records_section.dart';

class PlatformNetworkCommercialTab extends StatelessWidget {
  const PlatformNetworkCommercialTab({
    required this.controller,
    required this.onCreateSubscriptionRequested,
    required this.onApproveTrialRequested,
    super.key,
  });

  final PlatformNetworkCommercialController controller;
  final VoidCallback onCreateSubscriptionRequested;
  final ValueChanged<int> onApproveTrialRequested;

  @override
  Widget build(BuildContext context) => Obx(
    () => SingleChildScrollView(
      padding: const EdgeInsetsDirectional.only(top: 14, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.isLoading.value)
            const Center(child: ForuiCircularProgress()),
          if (controller.errorMessage.value != null)
            ForuiAlert(
              variant: ForuiAlertVariant.destructive,
              title: const Text('تعذر تحميل بيانات Billing'),
              subtitle: Text(controller.errorMessage.value!),
            ),
          if (controller.operationError.value != null)
            ForuiAlert(
              variant: ForuiAlertVariant.destructive,
              title: const Text('تعذر تنفيذ العملية'),
              subtitle: Text(controller.operationError.value!),
            ),
          if (controller.operationMessage.value != null)
            ForuiAlert(
              title: const Text('تم تحديث الإعداد التجاري'),
              subtitle: Text(controller.operationMessage.value!),
            ),
          PlatformNetworkBillingAccountSection(controller: controller),
          if (controller.selectedAccount.value != null) ...[
            const SizedBox(height: 12),
            PlatformNetworkPlanPriceSection(controller: controller),
          ],
          if (controller.trialPreview.value != null) ...[
            const SizedBox(height: 12),
            PlatformNetworkTrialPreviewSection(
              controller: controller,
              onCreateSubscriptionRequested: onCreateSubscriptionRequested,
            ),
          ],
          if (controller.subscriptions.isNotEmpty) ...[
            const SizedBox(height: 12),
            PlatformNetworkSubscriptionsSection(
              controller: controller,
              onApproveTrialRequested: onApproveTrialRequested,
            ),
          ],
          if (controller.purchaseResult.value != null) ...[
            const SizedBox(height: 12),
            PlatformNetworkPurchaseResultSection(controller: controller),
          ],
          const SizedBox(height: 16),
          PlatformNetworkFinancialRecordsSection(controller: controller),
        ],
      ),
    ),
  );
}
