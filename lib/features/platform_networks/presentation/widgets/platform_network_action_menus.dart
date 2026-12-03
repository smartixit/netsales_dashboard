import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';

class PlatformNetworkStatusActionMenu extends StatelessWidget {
  const PlatformNetworkStatusActionMenu({
    required this.network,
    required this.availableStatuses,
    required this.onStatusChanged,
    this.showStatusBadge = true,
    this.triggerLabel = 'تغيير الحالة',
    super.key,
  });

  final PlatformNetworkDirectoryEntity network;
  final List<NetworkStatus> availableStatuses;
  final void Function(NetworkStatus status, String reason) onStatusChanged;
  final bool showStatusBadge;
  final String triggerLabel;

  @override
  Widget build(BuildContext context) {
    final badge = CustomStatusBadge.fromPresentation(
      EnumPresentationRegistry.resolveNetworkStatus(
        NetworkStatus.fromWire(network.status),
        serverLabel: network.statusLabel,
      ),
      isCompact: true,
      showDot: true,
    );
    if (availableStatuses.isEmpty) {
      return showStatusBadge ? badge : const SizedBox.shrink();
    }

    return ForuiPopoverMenu(
      style: const .delta(),
      faded: null,
      divider: .full,
      menu: [
        .group(
          children: [
            for (final status in availableStatuses)
              .item(
                title: Text(_actionLabel(status)),
                onPress: () => _requestStatusChange(context, status),
              ),
          ],
        ),
      ],
      menuBuilder: (context, controller, menu) => menu!,
      builder: (context, controller, child) => child!,
      child: ForuiButton(
        size: .sm,
        variant: ForuiButtonVariant.ghost,
        onPress: () {},
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showStatusBadge)
              badge
            else ...[
              const Icon(Icons.swap_horiz_rounded, size: 15),
              const SizedBox(width: 5),
              Text(triggerLabel),
            ],
            const SizedBox(width: 5),
            const Icon(Icons.expand_more_rounded, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _requestStatusChange(
    BuildContext context,
    NetworkStatus status,
  ) async {
    final reason = await showPlatformNetworkStatusReasonDialog(
      context: context,
      networkName: network.name,
      targetStatus: status,
    );
    if (reason == null || reason.trim().length < 3) return;
    onStatusChanged(status, reason.trim());
  }

  String _actionLabel(NetworkStatus status) => switch (status) {
    NetworkStatus.active => 'إعادة تنشيط الشبكة',
    NetworkStatus.inactive => network.status == 'BANNED'
        ? 'فك الحظر (تبقى موقوفة)'
        : 'إيقاف الشبكة مؤقتاً',
    NetworkStatus.banned => 'حظر الشبكة',
    NetworkStatus.pending => 'قيد المراجعة',
    NetworkStatus.rejected => 'مرفوضة',
    NetworkStatus.unknown => 'حالة غير معروفة',
  };
}

class PlatformNetworkRowActionsMenu extends StatelessWidget {
  const PlatformNetworkRowActionsMenu({
    this.onOpen,
    this.onEdit,
    this.onDelete,
    this.onRestore,
    required this.canEdit,
    required this.canDelete,
    required this.canRestore,
    super.key,
  });

  final VoidCallback? onOpen;
  final Future<void> Function()? onEdit;
  final Future<void> Function()? onDelete;
  final Future<void> Function()? onRestore;
  final bool canEdit;
  final bool canDelete;
  final bool canRestore;

  @override
  Widget build(BuildContext context) => ForuiPopoverMenu(
    style: const .delta(maxWidth: 230),
    faded: null,
    divider: .full,
    menu: [
      .group(
        children: [
          if (onOpen != null)
            .item(
              title: const Text('فتح ملف الشبكة'),
              onPress: onOpen!,
            ),
          if (canEdit && onEdit != null)
            .item(
              title: const Text('تعديل بيانات الشبكة'),
              onPress: onEdit!,
            ),
          if (canDelete && onDelete != null)
            .item(
              title: const Text('نقل إلى سلة المحذوفات'),
              onPress: () async {
                final confirmed = await showPlatformNetworkDeleteConfirmation(
                  context: context,
                );
                if (confirmed) await onDelete!();
              },
            ),
          if (canRestore && onRestore != null)
            .item(
              title: const Text('استعادة الشبكة'),
              onPress: () async {
                final confirmed = await showPlatformNetworkRestoreConfirmation(
                  context: context,
                );
                if (confirmed) await onRestore!();
              },
            ),
        ],
      ),
    ],
    menuBuilder: (context, controller, menu) => menu!,
    builder: (context, controller, child) => child!,
    child: ForuiButton(
      size: .sm,
      variant: ForuiButtonVariant.ghost,
      onPress: () {},
      child: const Icon(Icons.more_horiz_rounded, size: 19),
    ),
  );
}

Future<String?> showPlatformNetworkStatusReasonDialog({
  required BuildContext context,
  required String networkName,
  required NetworkStatus targetStatus,
}) async {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final result = await showFDialog<String>(
    context: context,
    useSafeArea: true,
    style: const .delta(),
    builder: (context, style, animation) => FDialog(
      style: style,
      animation: animation,
      builder: (context, style) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Form(
          key: formKey,
          child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _networkActionTitle(targetStatus),
                style: AppTypography.headlineSmall.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                'الشبكة: $networkName',
                style: AppTypography.bodySmall.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                variant: targetStatus == NetworkStatus.banned
                    ? ForuiAlertVariant.destructive
                    : ForuiAlertVariant.primary,
                title: const Text('تأكيد الأثر الإداري'),
                subtitle: Text(_networkActionImpact(targetStatus)),
              ),
              SizedBox(height: AppSpacing.md),
              ForuiTextFormField(
                control: ForuiTextFieldControl.managed(controller: controller),
                label: const Text('سبب الإجراء'),
                hint: 'اكتب سبباً واضحاً سيُحفظ في سجل التدقيق',
                minLines: 3,
                maxLines: 5,
                maxLength: 255,
                validator: (value) => (value?.trim().length ?? 0) < 3
                    ? 'يجب إدخال سبب لا يقل عن 3 أحرف.'
                    : null,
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
                      variant: targetStatus == NetworkStatus.banned
                          ? ForuiButtonVariant.destructive
                          : ForuiButtonVariant.primary,
                      onPress: () {
                        if (formKey.currentState?.validate() ?? false) {
                          Navigator.of(context).pop(controller.text.trim());
                        }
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
    ),
    ),
  );
  controller.dispose();
  return result;
}

Future<bool> showPlatformNetworkDeleteConfirmation({
  required BuildContext context,
}) async {
  final confirmed = await showFDialog<bool>(
    context: context,
    useSafeArea: true,
    style: const .delta(),
    builder: (context, style, animation) => FDialog(
      style: style,
      animation: animation,
      builder: (context, style) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Text(
              'نقل الشبكة إلى سلة المحذوفات؟',
              style: AppTypography.headlineSmall.copyWith(
                color: context.colors.onSurface,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            const ForuiAlert(
              title: Text('حذف مؤقت قابل للاستعادة'),
              subtitle: Text(
                'لن يتم الحذف النهائي. ستختفي الشبكة من الدليل النشط ويمكن استعادتها من سلة المحذوفات بصلاحية مستقلة.',
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: ForuiButton(
                    variant: ForuiButtonVariant.outline,
                    onPress: () => Navigator.of(context).pop(false),
                    child: const Text('إلغاء'),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ForuiButton(
                    variant: ForuiButtonVariant.destructive,
                    onPress: () => Navigator.of(context).pop(true),
                    child: const Text('نقل إلى المحذوفات'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    ),
  );
  return confirmed == true;
}

Future<bool> showPlatformNetworkRestoreConfirmation({
  required BuildContext context,
}) async {
  final confirmed = await showFDialog<bool>(
    context: context,
    useSafeArea: true,
    style: const .delta(),
    builder: (context, style, animation) => FDialog(
      style: style,
      animation: animation,
      builder: (context, style) => Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'استعادة الشبكة إلى الدليل النشط؟',
              style: AppTypography.headlineSmall.copyWith(
                color: context.colors.onSurface,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            const ForuiAlert(
              title: Text('استعادة دون إعادة تفعيل'),
              subtitle: Text(
                'ستعود الشبكة إلى الدليل النشط بالحالة التشغيلية المسجلة قبل الحذف. إذا كانت موقوفة أو محظورة فلن يتم تجاوز ذلك.',
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: ForuiButton(
                    variant: ForuiButtonVariant.outline,
                    onPress: () => Navigator.of(context).pop(false),
                    child: const Text('إلغاء'),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ForuiButton(
                    onPress: () => Navigator.of(context).pop(true),
                    child: const Text('استعادة الشبكة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed == true;
}

String _networkActionTitle(NetworkStatus status) => switch (status) {
  NetworkStatus.active => 'إعادة تنشيط الشبكة',
  NetworkStatus.inactive => 'إيقاف الشبكة مؤقتاً أو رفع الحظر',
  NetworkStatus.banned => 'حظر الشبكة',
  NetworkStatus.pending => 'تغيير حالة قيد المراجعة',
  NetworkStatus.rejected => 'تغيير حالة مرفوضة',
  NetworkStatus.unknown => 'تغيير حالة الشبكة',
};

String _networkActionImpact(NetworkStatus status) => switch (status) {
  NetworkStatus.active =>
    'ستعود الشبكة إلى التشغيل بعد أن كانت موقوفة. تبقى قيود الاشتراك والاستحقاقات مطبقة.',
  NetworkStatus.inactive =>
    'ستتوقف العمليات التشغيلية للمالك والأعضاء. تبقى بيانات الشبكة وسجلاتها قابلة للقراءة.',
  NetworkStatus.banned =>
    'سيُمنع التشغيل داخل الشبكة. لا تُحذف الفواتير أو الالتزامات المالية أو سجلات التدقيق.',
  NetworkStatus.pending || NetworkStatus.rejected =>
    'طلبات التسجيل تُدار من مركز المراجعة ولا يمكن تغييرها من هذا الإجراء.',
  NetworkStatus.unknown => 'الحالة غير معروفة ولا يمكن تنفيذ انتقال عام لها.',
};
