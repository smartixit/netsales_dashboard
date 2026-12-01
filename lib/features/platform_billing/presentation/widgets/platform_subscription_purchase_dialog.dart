import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformSubscriptionPurchaseDialog extends StatelessWidget {
  const PlatformSubscriptionPurchaseDialog({
    required this.networkName,
    required this.accountLabel,
    required this.planLabel,
    required this.priceLabel,
    required this.policySummary,
    required this.onCancel,
    required this.onConfirm,
    super.key,
  });

  final String networkName;
  final String accountLabel;
  final String planLabel;
  final String priceLabel;
  final String policySummary;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'تأكيد إنشاء الاشتراك',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        FItemGroup(
          children: [
            FItem(
              title: const Text('الشبكة'),
              subtitle: Text(networkName),
            ),
            FItem(
              title: const Text('حساب الفوترة'),
              subtitle: Text(accountLabel),
            ),
            FItem(
              title: const Text('الخطة'),
              subtitle: Text(planLabel),
            ),
            FItem(
              title: const Text('السعر'),
              subtitle: Text(priceLabel),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FAlert(
          title: const Text('النتيجة التي ستطبق'),
          subtitle: Text(policySummary),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FButton(
                variant: FButtonVariant.outline,
                onPress: onCancel,
                child: const Text('العودة'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FButton(
                onPress: onConfirm,
                child: const Text('تأكيد الشراء'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
