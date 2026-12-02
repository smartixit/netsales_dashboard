import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformNetworkApprovalDialog extends StatelessWidget {
  const PlatformNetworkApprovalDialog({
    required this.onCancel,
    required this.onConfirm,
    super.key,
  });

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
          'تأكيد اعتماد الشبكة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        const ForuiAlert(
          title: Text('ما الذي سينفذه النظام؟'),
          subtitle: Text(
            'سيتم تفعيل الشبكة ومالكها وأجهزته، وإنشاء محفظة الشبكة وإعدادات الرسائل الأساسية. لن يتم إنشاء اشتراك أو بدء تجربة تلقائيًا.',
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ForuiButton(
                variant: ForuiButtonVariant.outline,
                onPress: onCancel,
                child: const Text('العودة للمراجعة'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ForuiButton(
                onPress: onConfirm,
                child: const Text('تأكيد الاعتماد'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
