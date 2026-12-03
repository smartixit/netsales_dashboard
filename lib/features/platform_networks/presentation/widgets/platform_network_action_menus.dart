import 'dart:async';

import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/widgets/menus/custom_popup_menu.dart';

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

    return CustomPopupMenu<NetworkStatus>(
      tooltip: triggerLabel,
      minWidth: 230,
      items: [
        for (final status in availableStatuses)
          CustomPopupItem<NetworkStatus>(
            value: status,
            label: _actionLabel(status),
            icon: _statusIcon(status),
            isDestructive: status == NetworkStatus.banned,
            iconColor: status == NetworkStatus.banned
                ? context.colors.error
                : context.colors.primary,
          ),
      ],
      onSelected: (status) =>
          unawaited(_requestStatusChange(context, status)),
      trigger: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showStatusBadge)
              badge
            else ...[
              Icon(
                Icons.swap_horiz_rounded,
                size: 15,
                color: context.colors.primary,
              ),
              const SizedBox(width: 5),
              Text(
                triggerLabel,
                style: AppTypography.labelMedium.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(width: 5),
            Icon(
              Icons.expand_more_rounded,
              size: 16,
              color: context.colors.onSurfaceVariant,
            ),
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
    if (!context.mounted || reason == null || reason.trim().length < 3) return;
    onStatusChanged(status, reason.trim());
  }

  String _actionLabel(NetworkStatus status) => switch (status) {
    NetworkStatus.active => 'إعادة تنشيط الشبكة',
    NetworkStatus.inactive => network.status == 'BANNED'
        ? 'رفع الحظر (تبقى موقوفة)'
        : 'إيقاف الشبكة مؤقتاً',
    NetworkStatus.banned => 'حظر الشبكة',
    NetworkStatus.pending => 'قيد المراجعة',
    NetworkStatus.rejected => 'مرفوضة',
    NetworkStatus.unknown => 'حالة غير معروفة',
  };

  IconData _statusIcon(NetworkStatus status) => switch (status) {
    NetworkStatus.active => Icons.check_circle_outline_rounded,
    NetworkStatus.inactive => Icons.pause_circle_outline_rounded,
    NetworkStatus.banned => Icons.block_rounded,
    NetworkStatus.pending => Icons.hourglass_empty_rounded,
    NetworkStatus.rejected => Icons.cancel_outlined,
    NetworkStatus.unknown => Icons.help_outline_rounded,
  };
}

enum _PlatformNetworkRowAction { open, edit, delete, restore }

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
  Widget build(BuildContext context) {
    final items = <CustomPopupEntry<_PlatformNetworkRowAction>>[
      if (onOpen != null)
        const CustomPopupItem<_PlatformNetworkRowAction>(
          value: _PlatformNetworkRowAction.open,
          label: 'فتح ملف الشبكة',
          icon: Icons.open_in_new_rounded,
        ),
      if (canEdit && onEdit != null)
        const CustomPopupItem<_PlatformNetworkRowAction>(
          value: _PlatformNetworkRowAction.edit,
          label: 'تعديل بيانات الشبكة',
          icon: Icons.edit_outlined,
        ),
      if (canDelete && onDelete != null)
        const CustomPopupItem<_PlatformNetworkRowAction>(
          value: _PlatformNetworkRowAction.delete,
          label: 'نقل إلى سلة المحذوفات',
          icon: Icons.delete_outline_rounded,
          isDestructive: true,
        ),
      if (canRestore && onRestore != null)
        const CustomPopupItem<_PlatformNetworkRowAction>(
          value: _PlatformNetworkRowAction.restore,
          label: 'استعادة الشبكة',
          icon: Icons.restore_rounded,
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return CustomPopupMenu<_PlatformNetworkRowAction>(
      tooltip: 'إدارة الشبكة',
      minWidth: 230,
      items: items,
      onSelected: (action) => unawaited(_handleAction(context, action)),
      trigger: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: context.colors.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.more_horiz_rounded,
          size: 19,
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    _PlatformNetworkRowAction action,
  ) async {
    switch (action) {
      case _PlatformNetworkRowAction.open:
        onOpen?.call();
        return;
      case _PlatformNetworkRowAction.edit:
        await onEdit?.call();
        return;
      case _PlatformNetworkRowAction.delete:
        final confirmed = await showPlatformNetworkDeleteConfirmation(
          context: context,
        );
        if (context.mounted && confirmed) await onDelete?.call();
        return;
      case _PlatformNetworkRowAction.restore:
        final confirmed = await showPlatformNetworkRestoreConfirmation(
          context: context,
        );
        if (context.mounted && confirmed) await onRestore?.call();
        return;
    }
  }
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
