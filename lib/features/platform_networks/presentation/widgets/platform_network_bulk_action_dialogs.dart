import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

Future<String?> showPlatformNetworkBulkStatusReasonDialog({
  required BuildContext context,
  required NetworkStatus status,
  required int selectedCount,
}) async {
  final reasonController = TextEditingController();
  try {
    return await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final colors = dialogContext.colors;
        return Dialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xlRadius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: AppRadius.lgRadius,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.admin_panel_settings_outlined,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تأكيد تغيير حالة الشبكات',
                              style: AppTypography.titleMedium.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'سيتم تعيين الحالة «${status.label}» على $selectedCount شبكة.',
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
                  Text(
                    'سبب الإجراء الإداري',
                    style: AppTypography.labelLarge.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: reasonController,
                    autofocus: true,
                    minLines: 3,
                    maxLines: 4,
                    maxLength: 255,
                    decoration: InputDecoration(
                      hintText: 'اكتب سببًا واضحًا لتوثيقه في سجل التدقيق…',
                      helperText: 'من 3 إلى 255 حرفًا',
                      filled: true,
                      fillColor: colors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.lgRadius,
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadius.lgRadius,
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadius.lgRadius,
                        borderSide: BorderSide(color: colors.primary, width: 1.5),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: ForuiButton(
                          variant: ForuiButtonVariant.outline,
                          onPress: () => Navigator.of(dialogContext).pop(),
                          child: const Text('إلغاء'),
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ForuiButton(
                          onPress: () {
                            final reason = reasonController.text.trim();
                            if (reason.length < 3 || reason.length > 255) {
                              return;
                            }
                            Navigator.of(dialogContext).pop(reason);
                          },
                          child: const Text('تأكيد الإجراء'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  } finally {
    reasonController.dispose();
  }
}

Future<bool> showPlatformNetworkBulkConfirmation({
  required BuildContext context,
  required int selectedCount,
  required bool isRestore,
}) async {
  final title = isRestore ? 'استعادة الشبكات المحددة' : 'حذف الشبكات المحددة';
  final description = isRestore
      ? 'ستتم إعادة $selectedCount شبكة إلى دليل الشبكات. سيُسجل الإجراء في سجل التدقيق.'
      : 'سيتم نقل $selectedCount شبكة إلى سلة المحذوفات. لن تُحذف بياناتها نهائيًا.';
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          final colors = dialogContext.colors;
          return Dialog(
            backgroundColor: colors.surface,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.xlRadius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      isRestore
                          ? Icons.restore_rounded
                          : Icons.delete_sweep_outlined,
                      size: 34,
                      color: isRestore ? colors.primary : colors.error,
                    ),
                    SizedBox(height: AppSpacing.md),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTypography.titleLarge.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: ForuiButton(
                            variant: ForuiButtonVariant.outline,
                            onPress: () => Navigator.of(dialogContext).pop(false),
                            child: const Text('إلغاء'),
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ForuiButton(
                            onPress: () => Navigator.of(dialogContext).pop(true),
                            child: Text(isRestore ? 'استعادة الشبكات' : 'نقل إلى السلة'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ) ??
      false;
}
