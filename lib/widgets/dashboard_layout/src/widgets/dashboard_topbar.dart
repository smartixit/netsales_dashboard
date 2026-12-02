import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:forui_lucide/forui_lucide.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';

import '../models/dashboard_user_profile.dart';

class DashboardTopbar extends StatelessWidget {
  const DashboardTopbar({
    required this.height,
    this.leading,
    this.contextInfo,
    this.search,
    this.notifications,
    this.actions,
    this.profile,
    this.onProfileTap,
    this.onProfileLogout,
    super.key,
  });

  final double height;
  final Widget? leading;
  final Widget? contextInfo;
  final Widget? search;
  final Widget? notifications;
  final List<Widget>? actions;
  final DashboardUserProfile? profile;
  final VoidCallback? onProfileTap;
  final VoidCallback? onProfileLogout;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    return Container(
      height: height,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colors.border.withValues(alpha: 0.82),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.emeraldDeep.withValues(alpha: 0.075),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (leading != null)
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                border: Border.all(color: theme.colors.border),
                borderRadius: BorderRadius.circular(13),
              ),
              child: leading,
            ),
          if (leading != null) const SizedBox(width: 16),
          if (search != null)
            Expanded(child: search!)
          else if (contextInfo != null)
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: contextInfo!,
              ),
            )
          else
            const Spacer(),
          if (notifications != null) ...[
            notifications!,
            const SizedBox(width: 10),
          ],
          for (final action in actions ?? const <Widget>[]) ...[
            action,
            const SizedBox(width: 10),
          ],
          if (profile != null) ...[
            const SizedBox(width: 6),
            Container(
              width: 1,
              height: 34,
              color: theme.colors.border.withValues(alpha: 0.88),
            ),
            const SizedBox(width: 15),
            _ProfileSummary(
              profile: profile!,
              onPressed: onProfileTap,
              onLogout: onProfileLogout,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({
    required this.profile,
    this.onPressed,
    this.onLogout,
  });

  final DashboardUserProfile profile;
  final VoidCallback? onPressed;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    return FPopover(
      semanticsLabel: 'قائمة حساب المستخدم',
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
      popoverBuilder: (context, controller) => _ProfileMenuPanel(
        profile: profile,
        onLogout: onLogout,
        onDismiss: controller.hide,
      ),
      builder: (context, controller, child) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: FTappable.static(
          key: const ValueKey<String>('platform-account-trigger'),
          semanticsLabel: 'قائمة حساب المستخدم',
          semanticsHint: 'فتح بيانات الحساب وخيارات الجلسة',
          onPress: () {
            onPressed?.call();
            unawaited(controller.toggle());
          },
          builder: (context, states, child) => AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 10, 5),
            decoration: BoxDecoration(
              color: states.contains(FTappableVariant.pressed)
                  ? colors.skyAccent.withValues(alpha: 0.09)
                  : states.contains(FTappableVariant.hovered)
                      ? colors.skyAccent.withValues(alpha: 0.045)
                      : colors.surfaceContainerLow,
              border: Border.all(
                color: states.contains(FTappableVariant.hovered)
                    ? colors.skyAccent.withValues(alpha: 0.28)
                    : theme.colors.border.withValues(alpha: 0.9),
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: child!,
          ),
          child: child,
        ),
      ),
      child: _ProfileTrigger(profile: profile),
    );
  }
}

class _ProfileTrigger extends StatelessWidget {
  const _ProfileTrigger({required this.profile});

  final DashboardUserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
        children: [
          _ProfileAvatar(profile: profile, size: 39),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 176),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (profile.subtitle != null)
                  Text(
                    profile.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            FLucideIcons.chevronDown,
            size: 16,
            color: colors.skyAccent,
          ),
        ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile, required this.size});

  final DashboardUserProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final initials = profile.initials ??
        (profile.name.isEmpty ? '?' : profile.name.substring(0, 1));

    final avatarUri = profile.avatarUrl == null
        ? null
        : Uri.tryParse(profile.avatarUrl!.trim());
    final hasRemoteAvatar = avatarUri != null &&
        (avatarUri.scheme == 'http' || avatarUri.scheme == 'https') &&
        avatarUri.host.isNotEmpty;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.executiveGoldAccent.withValues(alpha: 0.78),
          width: 1.25,
        ),
      ),
      child: hasRemoteAvatar
          ? FAvatar(
              image: NetworkImage(avatarUri.toString()),
              fallback: Text(initials),
            )
          : FAvatar.raw(child: Text(initials)),
    );
  }
}

class _ProfileMenuPanel extends StatelessWidget {
  const _ProfileMenuPanel({
    required this.profile,
    required this.onDismiss,
    this.onLogout,
  });

  final DashboardUserProfile profile;
  final Future<void> Function() onDismiss;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    final statusBackground = profile.isActive == null
        ? colors.infoContainer
        : profile.isActive!
            ? colors.successContainer
            : colors.errorContainer;
    final statusForeground = profile.isActive == null
        ? colors.onInfoContainer
        : profile.isActive!
            ? colors.onSuccessContainer
            : colors.onErrorContainer;
    final accountStatus = profile.accountStatus?.trim();
    final statusLabel = accountStatus != null && accountStatus.isNotEmpty
        ? accountStatus
        : profile.isActive == null
            ? null
            : profile.isActive!
                ? 'حساب نشط'
                : 'حساب غير نشط';

    return SizedBox(
      width: 324,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 13, 12),
              decoration: BoxDecoration(
                gradient: colors.executiveHeroGradient,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.executiveGoldAccent.withValues(alpha: 0.28),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _ProfileAvatar(profile: profile, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.md.copyWith(
                            color: const Color(0xFFFFFFFF),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (profile.subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            profile.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.xs.copyWith(
                              color: colors.executiveGoldAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (statusLabel != null) ...[
              const SizedBox(height: 13),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(9, 5, 10, 5),
                  decoration: BoxDecoration(
                    color: statusBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusForeground!.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusForeground,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        statusLabel,
                        style: theme.typography.body.xs.copyWith(
                          color: statusForeground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(height: 1, color: theme.colors.border),
            const SizedBox(height: 13),
            Text(
              'بيانات الحساب',
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (profile.email != null && profile.email!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _ProfileDetailLine(
                icon: FLucideIcons.mail,
                label: 'البريد الإلكتروني',
                value: profile.email!,
                accent: colors.skyAccent,
              ),
            ],
            if (profile.phoneNumber != null &&
                profile.phoneNumber!.trim().isNotEmpty) ...[
              const SizedBox(height: 9),
              _ProfileDetailLine(
                icon: FLucideIcons.phone,
                label: 'رقم الهاتف',
                value: profile.phoneNumber!,
                accent: colors.purpleAccent,
              ),
            ],
            if (profile.twoFactorEnabled != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 10, 9),
                decoration: BoxDecoration(
                  color: profile.twoFactorEnabled!
                      ? colors.infoContainer.withValues(alpha: 0.68)
                      : colors.warningContainer.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (profile.twoFactorEnabled!
                            ? colors.info
                            : colors.warning)
                        .withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      profile.twoFactorEnabled!
                          ? FLucideIcons.shieldCheck
                          : FLucideIcons.shieldAlert,
                      size: 17,
                      color: profile.twoFactorEnabled!
                          ? colors.info
                          : colors.warning,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        profile.twoFactorEnabled!
                            ? 'التحقق بخطوتين مفعّل'
                            : 'التحقق بخطوتين غير مفعّل',
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      profile.twoFactorEnabled!
                          ? FLucideIcons.check
                          : FLucideIcons.alertCircle,
                      size: 15,
                      color: profile.twoFactorEnabled!
                          ? colors.info
                          : colors.warning,
                    ),
                  ],
                ),
              ),
            ],
            if (onLogout != null) ...[
              const SizedBox(height: 14),
              Container(height: 1, color: theme.colors.border),
              const SizedBox(height: 11),
              SizedBox(
                width: 294,
                child: FTappable.static(
                  semanticsLabel: 'تسجيل الخروج من المنصة',
                  onPress: () async {
                    await onDismiss();
                    onLogout?.call();
                  },
                  builder: (context, states, child) => AnimatedContainer(
                    duration: const Duration(milliseconds: 110),
                    curve: Curves.easeOut,
                    padding: const EdgeInsetsDirectional.fromSTEB(11, 9, 12, 9),
                    decoration: BoxDecoration(
                      color: states.contains(FTappableVariant.hovered)
                          ? colors.errorContainer
                          : colors.errorContainer.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.error.withValues(
                          alpha: states.contains(FTappableVariant.hovered)
                              ? 0.30
                              : 0.18,
                        ),
                      ),
                    ),
                    child: child!,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        FLucideIcons.logOut,
                        size: 17,
                        color: colors.error,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'تسجيل الخروج من المنصة',
                          style: theme.typography.body.sm.copyWith(
                            color: colors.onErrorContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        FLucideIcons.arrowUpLeft,
                        size: 15,
                        color: colors.error.withValues(alpha: 0.8),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileDetailLine extends StatelessWidget {
  const _ProfileDetailLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: accent.withValues(alpha: 0.15)),
          ),
          child: Icon(icon, size: 15, color: accent),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
