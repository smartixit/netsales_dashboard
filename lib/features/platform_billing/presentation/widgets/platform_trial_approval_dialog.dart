import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformTrialApprovalDialog extends StatelessWidget {
  const PlatformTrialApprovalDialog({
    required this.planName,
    required this.impactSummary,
    required this.onCancel,
    required this.onConfirm,
    super.key,
  });

  final String planName;
  final String impactSummary;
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
          'اعتماد طلب التجربة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Text('الخطة: $planName'),
        const SizedBox(height: 10),
        ForuiAlert(
          title: const Text('أثر الموافقة'),
          subtitle: Text(impactSummary),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ForuiButton(
                variant: FButtonVariant.outline,
                onPress: onCancel,
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ForuiButton(
                onPress: onConfirm,
                child: const Text('اعتماد التجربة'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
