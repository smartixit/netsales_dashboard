import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformNetworkRejectDialog extends StatelessWidget {
  const PlatformNetworkRejectDialog({
    required this.reasonController,
    required this.onReasonChanged,
    required this.canSubmit,
    required this.onCancel,
    required this.onConfirm,
    super.key,
  });

  final TextEditingController reasonController;
  final ValueChanged<TextEditingValue> onReasonChanged;
  final bool canSubmit;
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
          'رفض طلب الشبكة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(
          'سيتم حفظ سبب الرفض وإشعار صاحب الشبكة. لا يمكن اعتماد الطلب بعد رفضه من هذه العملية.',
        ),
        const SizedBox(height: 16),
        ForuiTextFormField(
          control: ForuiTextFieldControl.managed(
            controller: reasonController,
            onChange: onReasonChanged,
          ),
          label: const Text('سبب الرفض'),
          hint: 'اكتب سببًا واضحًا لصاحب الطلب',
          minLines: 3,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ForuiButton(
                variant: ForuiButtonVariant.outline,
                onPress: onCancel,
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ForuiButton(
                variant: ForuiButtonVariant.destructive,
                onPress: canSubmit ? onConfirm : null,
                child: const Text('تأكيد الرفض'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
