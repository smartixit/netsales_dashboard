import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

Future<String?> showPlatformNetworkStatusReasonDialog(
  BuildContext context,
  NetworkStatus target,
) async {
  final reason = TextEditingController();
  final presentation = EnumPresentationRegistry.resolveNetworkStatus(target);
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: dialogContext.colors.surface,
          borderRadius: AppRadius.xlRadius,
          border: Border.all(color: dialogContext.colors.outlineVariant),
          boxShadow: AppElevation.level3(dialogContext),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(presentation.icon, color: dialogContext.colors.primary),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'تأكيد تغيير حالة الشبكة',
                    style: AppTypography.titleLarge.copyWith(
                      color: dialogContext.colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'سيتم تغيير الحالة إلى «${presentation.label}». أدخل سبب القرار ليُحفظ في سجل التدقيق.',
              style: AppTypography.bodySmall.copyWith(
                color: dialogContext.colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            TextField(
              controller: reason,
              minLines: 2,
              maxLines: 4,
              maxLength: 255,
              decoration: const InputDecoration(
                labelText: 'سبب القرار الإداري',
                hintText: 'اكتب سبباً واضحاً لا يقل عن 3 أحرف',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: AppSpacing.md),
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
                      final value = reason.text.trim();
                      if (value.length >= 3) {
                        Navigator.of(dialogContext).pop(value);
                      }
                    },
                    child: const Text('تأكيد القرار'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  reason.dispose();
  return result;
}

Future<Map<String, dynamic>?> showPlatformNetworkEditDialog(
  BuildContext context,
  PlatformNetworkDirectoryEntity network,
) async {
  final name = TextEditingController(text: network.name);
  final address = TextEditingController(text: network.address ?? '');
  final result = await showDialog<Map<String, dynamic>>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 520,
        padding: EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: dialogContext.colors.surface,
          borderRadius: AppRadius.xlRadius,
          border: Border.all(color: dialogContext.colors.outlineVariant),
          boxShadow: AppElevation.level3(dialogContext),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تعديل بيانات الشبكة',
              style: AppTypography.titleLarge.copyWith(
                color: dialogContext.colors.onSurface,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              'تعديل الحقول المسموح بها في عقد الشبكات المركزي.',
              style: AppTypography.bodySmall.copyWith(
                color: dialogContext.colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            TextField(
              controller: name,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'اسم الشبكة',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            TextField(
              controller: address,
              maxLength: 150,
              decoration: const InputDecoration(
                labelText: 'عنوان الشبكة',
                border: OutlineInputBorder(),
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
                      final value = name.text.trim();
                      if (value.isNotEmpty) {
                        Navigator.of(dialogContext).pop({
                          'network_name': value,
                          'network_address': address.text.trim().isEmpty
                              ? null
                              : address.text.trim(),
                        });
                      }
                    },
                    child: const Text('حفظ التعديلات'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  name.dispose();
  address.dispose();
  return result;
}

Future<bool> confirmPlatformNetworkDeletion(
  BuildContext context,
  PlatformNetworkDirectoryEntity network,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: dialogContext.colors.surface,
          borderRadius: AppRadius.xlRadius,
          border: Border.all(color: dialogContext.colors.outlineVariant),
          boxShadow: AppElevation.level3(dialogContext),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.delete_outline_rounded,
                size: 32, color: dialogContext.colors.error),
            SizedBox(height: AppSpacing.md),
            Text(
              'نقل الشبكة إلى سلة المحذوفات؟',
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge.copyWith(
                color: dialogContext.colors.onSurface,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'سيتم إخفاء «${network.name}» من الدليل النشط مع الاحتفاظ بسجلها وفق سياسة الحذف الناعم. لن يتم الحذف النهائي.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: dialogContext.colors.onSurfaceVariant,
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
                    child: const Text('نقل إلى السلة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}
