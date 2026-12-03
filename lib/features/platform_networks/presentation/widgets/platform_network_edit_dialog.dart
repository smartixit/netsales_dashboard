import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

Future<Map<String, dynamic>?> showPlatformNetworkEditDialog(
  BuildContext context,
  PlatformNetworkDirectoryEntity network,
) async {
  final name = TextEditingController(text: network.name);
  final address = TextEditingController(text: network.address ?? '');
  final formKey = GlobalKey<FormState>();
  final result = await showFDialog<Map<String, dynamic>>(
    context: context,
    useSafeArea: true,
    style: const .delta(),
    builder: (context, style, animation) => FDialog(
      style: style,
      animation: animation,
      builder: (context, style) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Form(
          key: formKey,
          child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تعديل بيانات الشبكة',
                style: AppTypography.headlineSmall.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                'تُحدّث الحقول المسموح بها فقط؛ لا يتم تغيير المالك أو بيانات حسابه من هنا.',
                style: AppTypography.bodySmall.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              ForuiTextFormField(
                control: ForuiTextFieldControl.managed(controller: name),
                label: const Text('اسم الشبكة'),
                hint: 'اسم ظاهر في دليل المنصة',
                maxLength: 50,
                validator: (value) => value?.trim().isEmpty ?? true
                    ? 'اسم الشبكة مطلوب.'
                    : null,
              ),
              SizedBox(height: AppSpacing.md),
              ForuiTextFormField(
                control: ForuiTextFieldControl.managed(controller: address),
                label: const Text('عنوان الشبكة'),
                hint: 'العنوان أو وصف الموقع (اختياري)',
                maxLength: 150,
              ),
              SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: ForuiButton(
                      variant: ForuiButtonVariant.outline,
                      onPress: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ForuiButton(
                      onPress: () {
                        if (formKey.currentState?.validate() ?? false) {
                          Navigator.of(context).pop({
                            'network_name': name.text.trim(),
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
    ),
    ),
  );
  name.dispose();
  address.dispose();
  return result;
}
