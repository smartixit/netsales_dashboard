import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/enums/security_ban_status.dart';
import 'package:netsales_dashboard/core/enums/user_device_status.dart';
import 'package:netsales_dashboard/core/enums/user_session_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_button.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:get/get.dart';

class PlatformNetworkMemberSecurityDialog extends StatelessWidget {
  const PlatformNetworkMemberSecurityDialog({
    required this.controller,
    required this.member,
    required this.onRefreshMembers,
    super.key,
  });

  final PlatformNetworkMemberSecurityController controller;
  final PlatformNetworkMemberEntity member;
  final Future<void> Function() onRefreshMembers;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlRadius),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 980,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          minWidth: 360,
        ),
        child: Obx(() {
          final isLoading = controller.isLoading.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SecurityDialogHeader(
                member: member,
                controller: controller,
                onClose: () => Navigator.of(context).pop(),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              if (controller.operationMessage.value != null ||
                  controller.operationError.value != null ||
                  controller.errorMessage.value != null)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (controller.operationMessage.value != null)
                        ForuiAlert(
                          title: const Text('تم تنفيذ الإجراء الأمني'),
                          subtitle: Text(controller.operationMessage.value!),
                        ),
                      if (controller.operationError.value != null)
                        ForuiAlert(
                          variant: ForuiAlertVariant.destructive,
                          title: const Text('تعذر تنفيذ الإجراء الأمني'),
                          subtitle: Text(controller.operationError.value!),
                        ),
                      if (controller.errorMessage.value != null)
                        ForuiAlert(
                          variant: ForuiAlertVariant.destructive,
                          title: const Text('تعذر تحميل بيانات الأمان'),
                          subtitle: Text(controller.errorMessage.value!),
                        ),
                    ],
                  ),
                ),
              if (controller.canViewAnySecurity)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: _SecuritySectionTabs(controller: controller),
                ),
              Expanded(
                child: isLoading && !_hasVisibleData
                    ? const CustomStateView.loading(
                        title: 'جارٍ تحميل بيانات الأمان',
                        subtitle: 'نسترجع الجلسات والأجهزة وسجل الحظر من الخادم.',
                        presentation: CustomStatePresentation.skeletonOnly,
                        skeleton: CustomStateSkeleton(
                          layout: CustomStateSkeletonLayout.list,
                          itemCount: 4,
                          cardHeight: 76,
                          hasLeading: true,
                          hasTrailing: true,
                        ),
                      )
                    : _sectionContent(context),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تُسجل الإجراءات الأمنية في سجل النظام، وتُنفذ بصلاحيات المنصة المحددة.',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    CustomButton.outline(
                      text: 'إغلاق',
                      size: AppButtonSize.small,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  bool get _hasVisibleData =>
      controller.sessions.isNotEmpty ||
      controller.devices.isNotEmpty ||
      controller.userBans.isNotEmpty;

  Widget _sectionContent(BuildContext context) {
    final section = controller.selectedSection.value;
    if (!controller.canViewAnySecurity) {
      return _NoReadAccessPanel(
        controller: controller,
        onRefreshMembers: onRefreshMembers,
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: switch (section) {
        'sessions' => _SessionsSection(
            key: const ValueKey('security-sessions'),
            controller: controller,
          ),
        'devices' => _DevicesSection(
            key: const ValueKey('security-devices'),
            controller: controller,
          ),
        _ => _BansSection(
            key: const ValueKey('security-bans'),
            controller: controller,
            onRefreshMembers: onRefreshMembers,
          ),
      },
    );
  }
}

class _SecurityDialogHeader extends StatelessWidget {
  const _SecurityDialogHeader({
    required this.member,
    required this.controller,
    required this.onClose,
  });

  final PlatformNetworkMemberEntity member;
  final PlatformNetworkMemberSecurityController controller;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: AppRadius.lgRadius,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.admin_panel_settings_outlined,
              color: colors.onErrorContainer,
              size: 23,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مركز الأمان والوصول',
                  style: AppTypography.titleLarge.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  '${member.userName} · ${member.phoneNumber}',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (controller.canViewAnySecurity)
            CustomButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'تحديث بيانات الأمان',
              size: AppButtonSize.small,
              onPressed: controller.isLoading.value ||
                      controller.isProcessing.value
                  ? null
                  : controller.reloadSecurityProfile,
            ),
          SizedBox(width: AppSpacing.xs),
          CustomButton.icon(
            icon: const Icon(Icons.close_rounded),
            tooltip: 'إغلاق',
            size: AppButtonSize.small,
              onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _SecuritySectionTabs extends StatelessWidget {
  const _SecuritySectionTabs({required this.controller});

  final PlatformNetworkMemberSecurityController controller;

  @override
  Widget build(BuildContext context) {
    final tabs = <({String key, String label, IconData icon, bool visible})>[
      (
        key: 'sessions',
        label: 'الجلسات',
        icon: Icons.devices_other_rounded,
        visible: controller.canViewSessions,
      ),
      (
        key: 'devices',
        label: 'الأجهزة',
        icon: Icons.phonelink_setup_rounded,
        visible: controller.canViewDevices,
      ),
      (
        key: 'bans',
        label: 'الحظر الأمني',
        icon: Icons.gpp_bad_outlined,
        visible: controller.canViewUserBans || controller.canViewDevices ||
            controller.canBanUser || controller.canUnbanUser,
      ),
    ].where((tab) => tab.visible).toList(growable: false);

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final tab in tabs)
          Obx(() {
            final selected = controller.selectedSection.value == tab.key;
            return ForuiButton(
              size: .sm,
              variant: selected
                  ? ForuiButtonVariant.primary
                  : ForuiButtonVariant.outline,
              onPress: controller.isProcessing.value
                  ? null
                  : () => controller.selectSection(tab.key),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(tab.icon, size: 15),
                  SizedBox(width: AppSpacing.xs),
                  Text(tab.label),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _SessionsSection extends StatelessWidget {
  const _SessionsSection({
    required this.controller,
    super.key,
  });

  final PlatformNetworkMemberSecurityController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sessions = controller.sessions;
      if (sessions.isEmpty) {
        return const _SecurityEmptyState(
          title: 'لا توجد جلسات نشطة',
          message: 'لا توجد جلسات صالحة حالياً لهذا المستخدم.',
          icon: Icons.devices_other_outlined,
        );
      }
      return ListView.separated(
        padding: EdgeInsets.all(AppSpacing.lg),
        itemCount: sessions.length,
        separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => _SessionTile(
          session: sessions[index],
          controller: controller,
        ),
      );
    });
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.controller,
  });

  final PlatformSecuritySessionEntity session;
  final PlatformNetworkMemberSecurityController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final presentation = EnumPresentationRegistry.resolveUserSessionStatus(
      UserSessionStatus.fromWire(session.status),
      serverLabel: session.statusLabel,
    );
    return _SecurityRecordCard(
      leadingIcon: session.isCurrent
          ? Icons.laptop_chromebook_rounded
          : Icons.devices_rounded,
      title: session.userAgent?.isNotEmpty == true
          ? session.userAgent!
          : 'جلسة تسجيل دخول',
      subtitle: [
        if (session.ipAddress?.isNotEmpty == true) session.ipAddress!,
        if (session.deviceUuid?.isNotEmpty == true)
          'الجهاز ${session.deviceUuid}',
      ].join(' · '),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CustomStatusBadge.fromPresentation(
            presentation,
            isCompact: true,
            showDot: true,
          ),
          if (session.isCurrent) ...[
            SizedBox(height: AppSpacing.xxs),
            Text(
              'الجلسة الحالية',
              style: AppTypography.caption.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      details: [
        _DetailValue(label: 'بدأت', value: session.loggedAt ?? '—'),
        _DetailValue(
          label: 'آخر نشاط',
          value: session.lastActivityAt ?? '—',
        ),
        _DetailValue(label: 'تنتهي', value: session.expiresAt ?? '—'),
      ],
      action: controller.canTerminateSession && !session.isCurrent
          ? CustomButton.danger(
              text: 'إنهاء الجلسة',
              size: AppButtonSize.small,
              prefix: const Icon(Icons.logout_rounded, size: 15),
              loading: controller.isProcessing.value,
              onPressed: controller.isProcessing.value
                  ? null
                  : () => _confirmTerminate(context, session, controller),
            )
          : null,
    );
  }
}

Future<void> _confirmTerminate(
  BuildContext context,
  PlatformSecuritySessionEntity session,
  PlatformNetworkMemberSecurityController controller,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('إنهاء الجلسة'),
      content: const Text(
        'سيتم إبطال هذه الجلسة فوراً، ولن تتمكن من إرسال طلبات جديدة بها.',
      ),
      actions: [
        CustomButton.text(
          text: 'تراجع',
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        CustomButton.danger(
          text: 'إنهاء الجلسة',
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  if (confirmed == true) await controller.terminateSession(session);
}

class _DevicesSection extends StatelessWidget {
  const _DevicesSection({
    required this.controller,
    super.key,
  });

  final PlatformNetworkMemberSecurityController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final devices = controller.devices;
      if (devices.isEmpty) {
        return const _SecurityEmptyState(
          title: 'لا توجد أجهزة مسجلة',
          message: 'لم يسجل هذا المستخدم أي جهاز يمكن عرضه في لوحة المنصة.',
          icon: Icons.phonelink_off_rounded,
        );
      }
      return ListView.separated(
        padding: EdgeInsets.all(AppSpacing.lg),
        itemCount: devices.length,
        separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => _DeviceTile(
          device: devices[index],
          controller: controller,
        ),
      );
    });
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.device,
    required this.controller,
  });

  final PlatformSecurityDeviceEntity device;
  final PlatformNetworkMemberSecurityController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = UserDeviceStatus.fromWire(device.status);
    final presentation = EnumPresentationRegistry.resolveUserDeviceStatus(
      status,
      serverLabel: device.statusLabel,
    );
    PlatformSecurityBanEntity? activeBan;
    for (final ban in device.bans) {
      if (ban.isActive) {
        activeBan = ban;
        break;
      }
    }
    return _SecurityRecordCard(
      leadingIcon: switch (device.type) {
        'ANDROID' => Icons.phone_android_rounded,
        'IOS' => Icons.phone_iphone_rounded,
        'WINDOWS' => Icons.desktop_windows_rounded,
        'WEB' => Icons.web_rounded,
        _ => Icons.devices_other_rounded,
      },
      title: device.name,
      subtitle: [
        device.typeLabel,
        if (device.isPrimary) 'الجهاز الأساسي',
        'معرف الجهاز: ${device.id}',
      ].join(' · '),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CustomStatusBadge.fromPresentation(
            presentation,
            isCompact: true,
            showDot: true,
          ),
          if (activeBan != null) ...[
            SizedBox(height: AppSpacing.xxs),
            CustomStatusBadge.fromPresentation(
              EnumPresentationRegistry.resolveSecurityBanStatus(
                SecurityBanStatus.active,
              ),
              isCompact: true,
            ),
          ],
        ],
      ),
      details: [
        _DetailValue(label: 'آخر استخدام', value: device.lastUsedAt ?? '—'),
        _DetailValue(label: 'UUID', value: device.uuid),
        _DetailValue(label: 'سجلات الحظر', value: device.bans.length.toString()),
      ],
      action: controller.canBanDevice && activeBan == null && status != UserDeviceStatus.banned
          ? CustomButton.danger(
              text: 'حظر الجهاز',
              size: AppButtonSize.small,
              prefix: const Icon(Icons.block_rounded, size: 15),
              loading: controller.isProcessing.value,
              onPressed: controller.isProcessing.value
                  ? null
                  : () => _showBanDraft(
                      context,
                      controller,
                      title: 'حظر جهاز المستخدم',
                      onConfirm: (type, reason, endAt) =>
                          controller.banDevice(
                        device,
                        banType: type,
                        reason: reason,
                        endAt: endAt,
                      ),
                    ),
            )
          : null,
      footer: device.bans.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'سجل حظر الجهاز',
                  style: AppTypography.labelLarge.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                for (final ban in device.bans)
                  _BanHistoryLine(
                    ban: ban,
                    canLift: controller.canUnbanDevice,
                    onLift: () => _confirmUnban(context, controller, ban, true),
                  ),
              ],
            ),
    );
  }
}

class _BansSection extends StatelessWidget {
  const _BansSection({
    required this.controller,
    required this.onRefreshMembers,
    super.key,
  });

  final PlatformNetworkMemberSecurityController controller;
  final Future<void> Function() onRefreshMembers;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Obx(() {
      final userBans = controller.userBans;
      return ListView(
        padding: EdgeInsets.all(AppSpacing.lg),
        children: [
          if (controller.canBanUser &&
              controller.selectedMember.value?.userStatus != 'BANNED' &&
              !userBans.any((ban) => ban.isActive))
            Container(
              margin: EdgeInsets.only(bottom: AppSpacing.md),
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.errorContainer.withValues(alpha: 0.45),
                borderRadius: AppRadius.lgRadius,
                border: Border.all(color: colors.error.withValues(alpha: 0.24)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تقييد حساب المستخدم',
                          style: AppTypography.titleSmall.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'هذا حظر شامل للحساب: يمنع صاحبه من الدخول إلى جميع الشبكات وينهي جميع جلساته النشطة، وليس مجرد تعليق لعضويته في هذه الشبكة.',
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomButton.danger(
                    text: 'حظر الحساب',
                    size: AppButtonSize.small,
                    prefix: const Icon(Icons.gpp_bad_outlined, size: 15),
                    loading: controller.isProcessing.value,
                    onPressed: controller.canBanSelectedUser
                        ? () => _showBanDraft(
                            context,
                            controller,
                            title: 'حظر حساب عضو الشبكة',
                            scopeWarning: 'هذا الإجراء يطبق حظراً على الحساب بالكامل عبر جميع الشبكات، ويُنهي جلساته النشطة. لا يقتصر أثره على هذه الشبكة.',
                            onConfirm: (type, reason, endAt) async {
                              await controller.banSelectedUser(
                                banType: type,
                                reason: reason,
                                endAt: endAt,
                              );
                              if (controller.operationMessage.value != null) {
                                await onRefreshMembers();
                              }
                            },
                          )
                        : null,
                  ),
                ],
              ),
            ),
          if (controller.canViewUserBans) ...[
            Text(
              'تاريخ حظر الحساب',
              style: AppTypography.titleSmall.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            if (userBans.isEmpty)
              const _SecurityEmptyState(
                title: 'لا يوجد حظر مسجل للحساب',
                message: 'سوف تظهر هنا سجلات الحظر الدائم والمؤقت وعمليات رفعه.',
                icon: Icons.verified_user_outlined,
              )
            else
              for (final ban in userBans)
                _BanHistoryLine(
                  ban: ban,
                  canLift: controller.canUnbanUser,
                  onLift: () async {
                    final lifted = await _confirmUnban(
                      context,
                      controller,
                      ban,
                      false,
                    );
                    if (lifted) await onRefreshMembers();
                  },
                ),
          ],
          if (controller.canViewDevices &&
              controller.devices.any((device) => device.bans.isNotEmpty)) ...[
            SizedBox(height: AppSpacing.lg),
            Text(
              'تاريخ حظر الأجهزة',
              style: AppTypography.titleSmall.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            for (final device in controller.devices)
              for (final ban in device.bans)
                _BanHistoryLine(
                  ban: ban,
                  canLift: controller.canUnbanDevice,
                  onLift: () => _confirmUnban(context, controller, ban, true),
                ),
          ],
          if (!controller.canViewUserBans && !controller.canViewDevices)
            const _SecurityEmptyState(
              title: 'لا تتوفر صلاحية قراءة سجلات الحظر',
              message: 'يمكن تنفيذ الحظر المصرح به فقط؛ تتطلب معاينة السجل صلاحية القراءة المقابلة.',
              icon: Icons.lock_outline_rounded,
            ),
        ],
      );
    });
  }
}

class _BanHistoryLine extends StatelessWidget {
  const _BanHistoryLine({
    required this.ban,
    required this.canLift,
    required this.onLift,
  });

  final PlatformSecurityBanEntity ban;
  final bool canLift;
  final VoidCallback onLift;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = SecurityBanStatus.fromActive(ban.isActive);
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.xs),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.mdRadius,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            ban.isActive ? Icons.gpp_bad_rounded : Icons.verified_user_outlined,
            color: ban.isActive ? colors.error : colors.onSurfaceVariant,
            size: 20,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'حظر #${ban.id}',
                      style: AppTypography.labelLarge.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    CustomStatusBadge.fromPresentation(
                      EnumPresentationRegistry.resolveSecurityBanStatus(status),
                      isCompact: true,
                    ),
                    Text(
                      ban.banTypeLabel,
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (ban.reason?.isNotEmpty == true) ...[
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    ban.reason!,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                SizedBox(height: AppSpacing.xxs),
                Text(
                  'من ${ban.startAt ?? '—'} · إلى ${ban.endAt ?? 'دون تاريخ انتهاء'}'
                  '${ban.bannedByName == null ? '' : ' · بواسطة ${ban.bannedByName}'}',
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (ban.isActive && canLift)
            CustomButton.outline(
              text: 'رفع الحظر',
              size: AppButtonSize.small,
              onPressed: onLift,
            ),
        ],
      ),
    );
  }
}

Future<bool> _confirmUnban(
  BuildContext context,
  PlatformNetworkMemberSecurityController controller,
  PlatformSecurityBanEntity ban,
  bool isDeviceBan,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('رفع الحظر الأمني'),
      content: Text(
        'سيتم رفع الحظر رقم ${ban.id} وتسجيل القرار في سجل التدقيق. لا يؤدي ذلك إلى حذف سجل الحظر.',
      ),
      actions: [
        CustomButton.text(
          text: 'إلغاء',
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        CustomButton.primary(
          text: 'تأكيد رفع الحظر',
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  if (isDeviceBan) {
    await controller.unbanDevice(ban);
  } else {
    await controller.unbanUser(ban);
  }
  return controller.operationError.value == null &&
      controller.operationMessage.value != null;
}

Future<void> _showBanDraft(
  BuildContext context,
  PlatformNetworkMemberSecurityController controller, {
  required String title,
  String? scopeWarning,
  required Future<void> Function(String type, String reason, String? endAt)
      onConfirm,
}) async {
  controller.beginBanDraft();
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Obx(() {
      final type = controller.banTypeDraft.value;
      final reason = controller.banReasonDraft.value;
      final selectedDate = controller.banEndAtDraft.value;
      final canSubmit = controller.isBanDraftValid &&
          !controller.isProcessing.value;
      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (scopeWarning != null) ...[
                ForuiAlert(
                  variant: ForuiAlertVariant.destructive,
                  title: const Text('نطاق تأثير الحظر'),
                  subtitle: Text(scopeWarning),
                ),
                SizedBox(height: AppSpacing.md),
              ],
              Text(
                'نوع الحظر',
                style: AppTypography.labelLarge.copyWith(
                  color: Theme.of(dialogContext).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: ForuiButton(
                      size: .sm,
                      variant: type == 'PERMANENT'
                          ? ForuiButtonVariant.primary
                          : ForuiButtonVariant.outline,
                      onPress: () => controller.setBanTypeDraft('PERMANENT'),
                      child: const Text('دائم'),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ForuiButton(
                      size: .sm,
                      variant: type == 'TEMPORARY'
                          ? ForuiButtonVariant.primary
                          : ForuiButtonVariant.outline,
                      onPress: () => controller.setBanTypeDraft('TEMPORARY'),
                      child: const Text('مؤقت'),
                    ),
                  ),
                ],
              ),
              if (type == 'TEMPORARY') ...[
                SizedBox(height: AppSpacing.md),
                CustomButton.outline(
                  text: selectedDate == null
                      ? 'تحديد تاريخ انتهاء الحظر'
                      : 'ينتهي في ${_formatDate(selectedDate)}',
                  prefix: const Icon(Icons.calendar_month_outlined, size: 16),
                  onPressed: () async {
                    final now = DateTime.now();
                    final selected = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedDate ??
                          DateTime(now.year, now.month, now.day + 1),
                      firstDate: DateTime(now.year, now.month, now.day + 1),
                      lastDate: DateTime(now.year + 10),
                    );
                    if (selected != null) {
                      controller.setBanEndAtDraft(selected);
                    }
                  },
                ),
              ],
              SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller.banReasonController,
                minLines: 3,
                maxLines: 4,
                maxLength: 255,
                onChanged: controller.setBanReasonDraft,
                decoration: const InputDecoration(
                  labelText: 'سبب الحظر',
                  hintText: 'اكتب سبباً واضحاً للقرار الأمني (3 أحرف على الأقل)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              Text(
                'السبب إلزامي ويُحفظ ضمن سجل التدقيق الأمني.',
                style: AppTypography.caption.copyWith(
                  color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        actions: [
          CustomButton.text(
            text: 'إلغاء',
            onPressed: controller.isProcessing.value
                ? null
                : () => Navigator.of(dialogContext).pop(),
          ),
          CustomButton.danger(
            text: 'تطبيق الحظر',
            loading: controller.isProcessing.value,
            onPressed: canSubmit
                ? () async {
                    final endAt = controller.banEndAtDraftValue;
                    await onConfirm(
                      type,
                      reason.trim(),
                      endAt,
                    );
                    if (dialogContext.mounted &&
                        controller.operationError.value == null &&
                        controller.operationMessage.value != null) {
                      Navigator.of(dialogContext).pop();
                    }
                  }
                : null,
          ),
        ],
      );
    }),
  );
}

String _formatDate(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

class _NoReadAccessPanel extends StatelessWidget {
  const _NoReadAccessPanel({
    required this.controller,
    required this.onRefreshMembers,
  });

  final PlatformNetworkMemberSecurityController controller;
  final Future<void> Function() onRefreshMembers;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 36,
              color: context.colors.onSurfaceVariant,
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              'لا توجد صلاحية لقراءة الجلسات أو الأجهزة',
              style: AppTypography.titleSmall.copyWith(
                color: context.colors.onSurface,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              'حظر الحساب هنا يوقفه في جميع الشبكات وينهي كل الجلسات. لا يقتصر تأثيره على العضوية الحالية.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (controller.canBanSelectedUser)
              Padding(
                padding: EdgeInsets.only(top: AppSpacing.md),
                child: CustomButton.danger(
                  text: 'حظر الحساب',
                  onPressed: () => _showBanDraft(
                    context,
                    controller,
                    title: 'حظر حساب عضو الشبكة',
                    scopeWarning: 'هذا الإجراء يطبق حظراً على الحساب بالكامل عبر جميع الشبكات، ويُنهي جلساته النشطة. لا يقتصر أثره على هذه الشبكة.',
                    onConfirm: (type, reason, endAt) async {
                      await controller.banSelectedUser(
                        banType: type,
                        reason: reason,
                        endAt: endAt,
                      );
                      if (controller.operationMessage.value != null) {
                        await onRefreshMembers();
                      }
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SecurityRecordCard extends StatelessWidget {
  const _SecurityRecordCard({
    required this.leadingIcon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.details,
    this.action,
    this.footer,
  });

  final IconData leadingIcon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final List<_DetailValue> details;
  final Widget? action;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppElevation.level1(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: AppRadius.mdRadius,
                ),
                alignment: Alignment.center,
                child: Icon(leadingIcon, color: colors.primary, size: 20),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              trailing,
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: details
                .map((detail) => _DetailValueWidget(detail: detail))
                .toList(growable: false),
          ),
          if (action != null) ...[
            SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: action!,
            ),
          ],
          if (footer != null) ...[
            SizedBox(height: AppSpacing.md),
            Divider(height: 1, color: colors.outlineVariant),
            SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _DetailValue {
  const _DetailValue({required this.label, required this.value});
  final String label;
  final String value;
}

class _DetailValueWidget extends StatelessWidget {
  const _DetailValueWidget({required this.detail});

  final _DetailValue detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.label,
            style: AppTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.xxs),
          Text(
            detail.value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecurityEmptyState extends StatelessWidget {
  const _SecurityEmptyState({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 34, color: colors.onSurfaceVariant),
          SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: AppTypography.titleSmall.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
