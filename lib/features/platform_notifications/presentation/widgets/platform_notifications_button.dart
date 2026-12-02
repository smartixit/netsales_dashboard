import 'dart:async';

import 'package:flutter/material.dart' show CircularProgressIndicator, Tooltip;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/entities/platform_notification_entity.dart';
import 'package:netsales_dashboard/features/platform_notifications/presentation/controllers/platform_notification_controller.dart';

class PlatformNotificationsButton extends StatelessWidget {
  const PlatformNotificationsButton({
    required this.controller,
    super.key,
  });

  final PlatformNotificationController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.canViewNotifications) return const SizedBox.shrink();

    final theme = FBuildContext(context).theme;
    final colors = context.colors;

    return FPopover(
      semanticsLabel: 'مركز إشعارات المنصة',
      popoverAnchor: AlignmentDirectional.topEnd,
      childAnchor: AlignmentDirectional.bottomEnd,
      style: FPopoverStyleDelta.delta(
        decoration: DecorationDelta.value(
          BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: theme.colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.emeraldDeep.withValues(alpha: 0.18),
                blurRadius: 30,
                spreadRadius: 1,
                offset: const Offset(0, 13),
              ),
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.06),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        popoverPadding: EdgeInsetsGeometryDelta.value(EdgeInsets.zero),
      ),
      popoverBuilder: (context, popoverController) =>
          _PlatformNotificationPanel(controller: controller),
      builder: (context, popoverController, child) => Tooltip(
        message: 'الإشعارات',
        child: FTappable.static(
          key: const ValueKey<String>('platform-notifications-trigger'),
          semanticsLabel: 'الإشعارات',
          semanticsHint: 'عرض أحدث إشعارات حساب المنصة',
          onPress: () {
            controller.onPopoverOpened();
            unawaited(popoverController.toggle());
          },
          builder: (context, states, child) => AnimatedContainer(
            key: const ValueKey<String>(
              'platform-notifications-trigger-surface',
            ),
            width: 42,
            height: 42,
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: states.contains(FTappableVariant.pressed)
                  ? colors.surfaceContainerHigh
                  : states.contains(FTappableVariant.hovered)
                      ? colors.surfaceContainer
                      : colors.surfaceContainerLow,
              border: Border.all(color: theme.colors.border),
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: child!,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Center(
                child: Icon(FLucideIcons.bell, size: 18),
              ),
              Obx(() {
                final count = controller.unreadCount.value;
                if (count <= 0) return const SizedBox.shrink();

                return PositionedDirectional(
                  top: -5,
                  end: -7,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.error,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.surface, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: colors.error.withValues(alpha: 0.22),
                          blurRadius: 7,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      count > 99 ? '99+' : count.toString(),
                      style: theme.typography.body.xs.copyWith(
                        color: colors.onError,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformNotificationPanel extends StatelessWidget {
  const _PlatformNotificationPanel({required this.controller});

  final PlatformNotificationController controller;

  @override
  Widget build(BuildContext context) {
    final theme = FBuildContext(context).theme;
    final colors = context.colors;

    return Obx(() {
      final notifications = controller.notifications.toList(growable: false);
      final unreadCount = controller.unreadCount.value;
      final isLoading = controller.isLoading.value;
      final error = controller.errorMessage.value;
      final operationError = controller.operationError.value;

      return SizedBox(
        width: 372,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Icon(
                      FLucideIcons.bellRing,
                      size: 18,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'الإشعارات',
                          style: theme.typography.body.md.copyWith(
                            color: theme.colors.foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          unreadCount == 0
                              ? 'لا توجد إشعارات غير مقروءة'
                              : '$unreadCount إشعار غير مقروء',
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _NotificationActionButton(
                    tooltip: 'تحديث الإشعارات',
                    icon: FLucideIcons.refreshCw,
                    onPressed: () => unawaited(controller.refreshNotifications()),
                  ),
                  const SizedBox(width: 5),
                  if (unreadCount > 0)
                    _NotificationActionButton(
                      tooltip: 'تحديد الكل كمقروء',
                      icon: FLucideIcons.checkCheck,
                      isLoading: controller.isMarkingAllRead.value,
                      onPressed: () => unawaited(controller.markAllAsRead()),
                    ),
                ],
              ),
              const SizedBox(height: 13),
              Container(height: 1, color: theme.colors.border),
              if (operationError != null) ...[
                const SizedBox(height: 9),
                _NotificationMessage(
                  message: operationError,
                  tone: colors.error,
                ),
              ],
              if (isLoading && notifications.isEmpty) ...[
                const SizedBox(height: 25),
                const Center(child: Text('جارٍ تحميل الإشعارات...')),
                const SizedBox(height: 25),
              ] else if (error != null && notifications.isEmpty) ...[
                const SizedBox(height: 18),
                Icon(
                  FLucideIcons.alertCircle,
                  size: 28,
                  color: colors.error,
                ),
                const SizedBox(height: 8),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 9),
                Center(
                  child: _NotificationTextAction(
                    label: 'إعادة المحاولة',
                    onPressed: () => unawaited(controller.refreshNotifications()),
                  ),
                ),
                const SizedBox(height: 10),
              ] else if (notifications.isEmpty) ...[
                const SizedBox(height: 24),
                Icon(
                  FLucideIcons.inbox,
                  size: 30,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'صندوق الإشعارات هادئ حالياً',
                  textAlign: TextAlign.center,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ستظهر هنا التنبيهات والأنشطة الموجهة إلى حسابك.',
                  textAlign: TextAlign.center,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 390),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var index = 0;
                            index < notifications.length;
                            index++) ...[
                          _PlatformNotificationRow(
                            notification: notifications[index],
                            isMarking: controller.markingNotificationIds
                                .contains(notifications[index].id),
                            onPressed: () => unawaited(
                              controller.markNotificationAsRead(
                                notifications[index].id,
                              ),
                            ),
                          ),
                          if (index < notifications.length - 1)
                            Container(
                              height: 1,
                              margin: const EdgeInsetsDirectional.only(
                                start: 48,
                                top: 2,
                                bottom: 2,
                              ),
                              color: theme.colors.border.withValues(
                                alpha: 0.62,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 9),
              Container(height: 1, color: theme.colors.border),
              const SizedBox(height: 9),
              Row(
                children: [
                  Icon(
                    FLucideIcons.shieldCheck,
                    size: 13,
                    color: colors.success,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'إشعارات حساب المنصة • تحديث تلقائي',
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _PlatformNotificationRow extends StatelessWidget {
  const _PlatformNotificationRow({
    required this.notification,
    required this.isMarking,
    required this.onPressed,
  });

  final PlatformNotificationEntity notification;
  final bool isMarking;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = FBuildContext(context).theme;
    final colors = context.colors;
    final date = notification.createdAt?.toLocal();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: FTappable.static(
        semanticsLabel: notification.title,
        semanticsHint: notification.isRead
            ? 'إشعار مقروء'
            : 'تحديد الإشعار كمقروء',
        onPress: onPressed,
        builder: (context, states, child) => AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          padding: const EdgeInsetsDirectional.fromSTEB(9, 9, 10, 9),
          decoration: BoxDecoration(
            color: states.contains(FTappableVariant.hovered)
                ? colors.surfaceContainer
                : notification.isRead
                    ? const Color(0x00000000)
                    : colors.primary.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: states.contains(FTappableVariant.hovered)
                  ? theme.colors.border
                  : notification.isRead
                      ? const Color(0x00000000)
                      : colors.primary.withValues(alpha: 0.10),
            ),
          ),
          child: child!,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: notification.isRead
                    ? colors.surfaceContainerLow
                    : colors.primary.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                FLucideIcons.bell,
                size: 16,
                color: notification.isRead
                    ? theme.colors.mutedForeground
                    : colors.primary,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.sm.copyWith(
                            color: theme.colors.foreground,
                            fontWeight: notification.isRead
                                ? FontWeight.w600
                                : FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(
                        notification.typeLabel ?? 'إشعار',
                        style: theme.typography.body.xs.copyWith(
                          color: colors.skyAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (date != null)
                        Text(
                          '${date.day.toString().padLeft(2, '0')}/'
                          '${date.month.toString().padLeft(2, '0')}/'
                          '${date.year}',
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      const Spacer(),
                      if (isMarking)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        )
                      else if (!notification.isRead)
                        Text(
                          'جديد',
                          style: theme.typography.body.xs.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationActionButton extends StatelessWidget {
  const _NotificationActionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = FBuildContext(context).theme;
    final colors = context.colors;

    return Tooltip(
      message: tooltip,
      child: FTappable.static(
        semanticsLabel: tooltip,
        onPress: onPressed,
        builder: (context, states, child) => AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: states.contains(FTappableVariant.hovered)
                ? colors.surfaceContainer
                : colors.surfaceContainerLow,
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: isLoading
              ? const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 1.4),
                )
              : child!,
        ),
        child: Icon(icon, size: 15, color: theme.colors.mutedForeground),
      ),
    );
  }
}

class _NotificationTextAction extends StatelessWidget {
  const _NotificationTextAction({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = FBuildContext(context).theme;
    return FTappable.static(
      semanticsLabel: label,
      onPress: onPressed,
      builder: (context, states, child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: child!,
      ),
      child: Text(
        label,
        style: theme.typography.body.sm.copyWith(
          color: theme.colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NotificationMessage extends StatelessWidget {
  const _NotificationMessage({
    required this.message,
    required this.tone,
  });

  final String message;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final theme = FBuildContext(context).theme;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        message,
        style: theme.typography.body.xs.copyWith(color: tone),
      ),
    );
  }
}
