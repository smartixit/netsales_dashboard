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
        ForuiItemGroup(
          children: [
            ForuiItem(
              title: const Text('الشبكة'),
              subtitle: Text(networkName),
            ),
            ForuiItem(
              title: const Text('حساب الفوترة'),
              subtitle: Text(accountLabel),
            ),
            ForuiItem(
              title: const Text('الخطة'),
              subtitle: Text(planLabel),
            ),
            ForuiItem(
              title: const Text('السعر'),
              subtitle: Text(priceLabel),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ForuiAlert(
          title: const Text('النتيجة التي ستطبق'),
          subtitle: Text(policySummary),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ForuiButton(
                variant: FButtonVariant.outline,
                onPress: onCancel,
                child: const Text('العودة'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ForuiButton(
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
