import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_status.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

class PlatformNetworkPurchaseResultSection extends StatelessWidget {
  const PlatformNetworkPurchaseResultSection({
    required this.controller,
    super.key,
  });

  final PlatformNetworkCommercialController controller;

  @override
  Widget build(BuildContext context) => Obx(
    () => ForuiCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'نتيجة العملية',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ForuiBadge(
              child: Text(
                controller.purchaseResult.value!.subscription.statusLabel,
              ),
            ),
            ForuiItemGroup(
              children: [
                ForuiItem(
                  title: const Text('الاشتراك'),
                  subtitle: Text(
                    '#${controller.purchaseResult.value!.subscription.id}',
                  ),
                ),
                ForuiItem(
                  title: const Text('الخطة'),
                  subtitle: Text(
                    controller.purchaseResult.value!.subscription.planName,
                  ),
                ),
                if (controller.purchaseResult.value!.subscription.trialStart != null)
                  ForuiItem(
                    title: const Text('بداية التجربة'),
                    subtitle: Text(
                      controller.purchaseResult.value!.subscription.trialStart!,
                    ),
                  ),
                if (controller.purchaseResult.value!.subscription.trialEnd != null)
                  ForuiItem(
                    title: const Text('نهاية التجربة'),
                    subtitle: Text(
                      controller.purchaseResult.value!.subscription.trialEnd!,
                    ),
                  ),
              ],
            ),
            if (controller.purchaseResult.value!.invoice != null)
              ForuiAlert(
                title: Text(
                  'صدرت الفاتورة ${controller.purchaseResult.value!.invoice!.number}',
                ),
                subtitle: Text(
                  'الحالة: ${controller.purchaseResult.value!.invoice!.statusLabel} · الإجمالي: ${controller.purchaseResult.value!.invoice!.total} ${controller.purchaseResult.value!.invoice!.currencyCode} · المتبقي: ${controller.purchaseResult.value!.invoice!.remaining} ${controller.purchaseResult.value!.invoice!.currencyCode}',
                ),
              ),
            if (controller.purchaseResult.value!.subscription.trialRedemptionStatus ==
                BillingTrialRedemptionStatus.reserved)
              const ForuiAlert(
                title: Text('التجربة محجوزة'),
                subtitle: Text(
                  'تم اعتماد حجز التجربة، لكن احتساب مدتها ينتظر أول تفعيل فعلي للخدمة.',
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
