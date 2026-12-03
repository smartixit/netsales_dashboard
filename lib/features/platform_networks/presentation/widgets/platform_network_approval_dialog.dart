import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_gradients.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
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
  Widget build(BuildContext context) {
    final colors = context.colors;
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
                  gradient: AppGradients.accentSoft(context, colors.success),
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(
                    color: colors.success.withValues(alpha: 0.22),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.verified_user_outlined,
                  color: colors.success,
                  size: 23,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تأكيد اعتماد الشبكة',
                      style: AppTypography.headlineSmall.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      'قرار إداري يفعّل الكيان على المنصة',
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
            title: const Text('الأثر التشغيلي للاعتماد'),
            subtitle: const Text(
              'سيتم تفعيل الشبكة ومالكها وأجهزته، وإنشاء محفظة الشبكة وإعدادات الرسائل الأساسية. لن يتم إنشاء اشتراك أو بدء تجربة تلقائياً.',
            ),
          ),
          SizedBox(height: AppSpacing.md),
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.mdRadius,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ImpactLine(
                  icon: Icons.check_circle_outline_rounded,
                  text: 'تتحول حالة الشبكة إلى نشطة.',
                ),
                SizedBox(height: 9),
                _ImpactLine(
                  icon: Icons.person_outline_rounded,
                  text: 'يُفعّل حساب المالك والأجهزة المرتبطة وفق دورة الخدمة.',
                ),
                SizedBox(height: 9),
                _ImpactLine(
                  icon: Icons.account_balance_wallet_outlined,
                  text: 'تُجهّز محفظة الشبكة وإعدادات الرسائل الأساسية.',
                ),
                SizedBox(height: 9),
                _ImpactLine(
                  icon: Icons.receipt_long_outlined,
                  text: 'لا يُنشأ اشتراك أو فاتورة تجارية تلقائياً.',
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: ForuiButton(
                  variant: ForuiButtonVariant.outline,
                  onPress: onCancel,
                  child: const Text('العودة للمراجعة'),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ForuiButton(
                  onPress: onConfirm,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('تأكيد الاعتماد'),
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

class _ImpactLine extends StatelessWidget {
  const _ImpactLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 17, color: context.colors.success),
      SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          text,
          style: AppTypography.bodySmall.copyWith(
            color: context.colors.onSurface,
          ),
        ),
      ),
    ],
  );
}
