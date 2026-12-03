import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final length = reasonController.text.trim().length;
    return Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: 0.09),
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(
                    color: colors.error.withValues(alpha: 0.22),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.gpp_bad_outlined,
                  color: colors.error,
                  size: 23,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رفض طلب الشبكة',
                      style: AppTypography.headlineSmall.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      'القرار سيُحفظ ضمن سجل الشبكة',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          ForuiAlert(
            variant: ForuiAlertVariant.destructive,
            title: const Text('تأكد من وضوح المبرر'),
            subtitle: const Text(
              'سيُحفظ سبب الرفض ويُرسل إلى صاحب الشبكة. لا يمكن التراجع عن قرار الرفض من هذه العملية.',
            ),
          ),
          SizedBox(height: AppSpacing.md),
          ForuiTextFormField(
            control: ForuiTextFieldControl.managed(
              controller: reasonController,
              onChange: onReasonChanged,
            ),
            label: const Text('سبب الرفض'),
            hint: 'اكتب مبرراً محدداً يمكن لصاحب الطلب فهمه',
            minLines: 4,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 255,
          ),
          SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  length < 3
                      ? 'الحد الأدنى 3 أحرف'
                      : 'سبب واضح ومحدد يساعد على معالجة الطلب لاحقاً',
                  style: AppTypography.caption.copyWith(
                    color: length < 3 ? colors.error : colors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                '$length / 255',
                style: AppTypography.caption.copyWith(
                  color: length > 255 ? colors.error : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: ForuiButton(
                  variant: ForuiButtonVariant.outline,
                  onPress: onCancel,
                  child: const Text('إلغاء'),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ForuiButton(
                  variant: ForuiButtonVariant.destructive,
                  onPress: canSubmit ? onConfirm : null,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.block_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('تأكيد الرفض'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
