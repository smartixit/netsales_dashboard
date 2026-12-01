import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

class PlatformNetworkSubscriptionsSection extends StatelessWidget {
  const PlatformNetworkSubscriptionsSection({
    required this.controller,
    required this.onApproveTrialRequested,
    super.key,
  });

  final PlatformNetworkCommercialController controller;
  final ValueChanged<int> onApproveTrialRequested;

  @override
  Widget build(BuildContext context) => Obx(
    () => ForuiCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'اشتراكات الشبكة',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ForuiItemGroup(
              children: controller.subscriptions
                  .map(
                    (subscription) => ForuiItem(
                      title: Text(subscription.planName),
                      subtitle: Text(
                        '${subscription.statusLabel} · ${subscription.currencyCode}',
                      ),
                      details: Text(
                        subscription.trialRedemptionStatus != null
                            ? '${controller.trialRedemptionStatusLabel(subscription)} · نهاية التجربة: ${subscription.trialEnd ?? '—'}'
                            : 'نهاية الفترة: ${subscription.currentPeriodEnd ?? '—'}',
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
            if (controller.pendingTrialApprovals.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'طلبات تجربة تنتظر الموافقة',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              ...controller.pendingTrialApprovals.map(
                (subscription) => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(subscription.planName),
                            Text(
                              controller.trialRedemptionStatusLabel(
                                subscription,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (controller.canApproveTrial)
                        ForuiButton(
                          size: FButtonSize.sm,
                          onPress: controller.isApprovingTrial.value
                              ? null
                              : () => onApproveTrialRequested(
                                  subscription.id,
                                ),
                          child: const Text('مراجعة الموافقة'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
