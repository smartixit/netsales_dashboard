import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

class PlatformNetworkTrialPreviewSection extends StatelessWidget {
  const PlatformNetworkTrialPreviewSection({
    required this.controller,
    required this.onCreateSubscriptionRequested,
    super.key,
  });

  final PlatformNetworkCommercialController controller;
  final VoidCallback onCreateSubscriptionRequested;

  @override
  Widget build(BuildContext context) => Obx(
    () => ForuiCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'معاينة نتيجة الاشتراك',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ForuiAlert(
              title: Text(
                controller.trialPreview.value!.purchaseReady
                    ? 'الاشتراك جاهز للإنشاء'
                    : 'لا يمكن إنشاء الاشتراك الآن',
              ),
              subtitle: Text(
                controller.hasTrialPolicy
                    ? 'توجد سياسة تجربة مؤهلة. سيطبق محرك Billing مدتها وشروط بدايتها وموافقتها تلقائيًا.'
                    : 'لن تُطبق تجربة على هذا السعر؛ سيُنشئ محرك Billing الاشتراك والفاتورة وفق قواعد الشراء.',
              ),
              variant: controller.trialPreview.value!.purchaseReady
                  ? FAlertVariant.primary
                  : FAlertVariant.destructive,
            ),
            ForuiItemGroup(
              children: [
                ForuiItem(
                  title: const Text('قيمة السعر'),
                  subtitle: Text(
                    '${controller.selectedPrice.value?.unitAmount ?? '—'} ${controller.trialPreview.value!.currencyCode}',
                  ),
                ),
                ForuiItem(
                  title: const Text('رسوم التأسيس'),
                  subtitle: Text(
                    '${controller.selectedPrice.value?.setupFee ?? '—'} ${controller.trialPreview.value!.currencyCode}',
                  ),
                ),
                ForuiItem(
                  title: const Text('أهلية التجربة'),
                  subtitle: Text(controller.trialEligibilityLabel),
                ),
                if (controller.hasTrialPolicy)
                  ForuiItem(
                    title: const Text('مدة التجربة'),
                    subtitle: Text(controller.trialDurationLabel),
                  ),
                if (controller.hasTrialPolicy)
                  ForuiItem(
                    title: const Text('موعد بدء التجربة'),
                    subtitle: Text(controller.trialStartTriggerLabel),
                  ),
                if (controller.hasTrialPolicy)
                  ForuiItem(
                    title: const Text('الموافقة اليدوية'),
                    subtitle: Text(controller.trialManualApprovalLabel),
                  ),
                if (controller.hasTrialPolicy)
                  ForuiItem(
                    title: const Text('نمط الأهلية'),
                    subtitle: Text(controller.trialEligibilityModeLabel),
                  ),
                if (controller.hasTrialPolicy)
                  ForuiItem(
                    title: const Text('نطاق استرداد التجربة'),
                    subtitle: Text(controller.trialRedemptionScopeLabel),
                  ),
                if (controller.hasTrialPolicy)
                  ForuiItem(
                    title: const Text('نمط الاستحقاق'),
                    subtitle: Text(controller.trialEntitlementModeLabel),
                  ),
              ],
            ),
            if (controller.hasTrialPolicy)
              ForuiAccordion(
                children: [
                  ForuiAccordionItem(
                    title: const Text('تفاصيل سياسة نهاية التجربة'),
                    child: Text(controller.trialEndBehaviorLabel),
                  ),
                ],
              ),
            if (controller.purchaseBlockerLabels.isNotEmpty)
              ...controller.purchaseBlockerLabels.map(
                (blocker) => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ForuiAlert(
                    variant: FAlertVariant.destructive,
                    title: Text(blocker),
                  ),
                ),
              ),
            if (controller.trialPreview.value!.purchaseReady &&
                controller.canCreateSubscription) ...[
              const SizedBox(height: 14),
              ForuiButton(
                onPress: controller.isPurchasing.value
                    ? null
                    : onCreateSubscriptionRequested,
                child: controller.isPurchasing.value
                    ? const ForuiCircularProgress()
                    : const Text('مراجعة وتأكيد إنشاء الاشتراك'),
              ),
            ],
            if (controller.trialPreview.value!.purchaseReady &&
                !controller.canCreateSubscription)
              const ForuiAlert(
                title: Text('صلاحية إنشاء الاشتراك غير متاحة'),
                subtitle: Text(
                  'يمكنك مراجعة بيانات الخطة والسعر، لكن حسابك لا يملك صلاحية تنفيذ الشراء.',
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
