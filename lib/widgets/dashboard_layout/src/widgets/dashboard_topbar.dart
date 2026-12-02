import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../models/dashboard_user_profile.dart';

class DashboardTopbar extends StatelessWidget {
  const DashboardTopbar({
    required this.height,
    this.leading,
    this.search,
    this.notifications,
    this.actions,
    this.profile,
    this.onProfileTap,
    super.key,
  });

  final double height;
  final Widget? leading;
  final Widget? search;
  final Widget? notifications;
  final List<Widget>? actions;
  final DashboardUserProfile? profile;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Container(
      height: height,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border(
          bottom: BorderSide(color: theme.colors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (leading != null)
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colors.card,
                border: Border.all(color: theme.colors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: leading,
            ),
          if (leading != null) const SizedBox(width: 14),
          if (search != null) Expanded(child: search!) else const Spacer(),
          if (notifications != null) ...[
            notifications!,
            const SizedBox(width: 8),
          ],
          for (final action in actions ?? const <Widget>[]) ...[
            action,
            const SizedBox(width: 8),
          ],
          if (profile != null) ...[
            const SizedBox(width: 6),
            Container(
              width: 1,
              height: 30,
              color: theme.colors.border,
            ),
            const SizedBox(width: 14),
            _ProfileSummary(
              profile: profile!,
              onPressed: onProfileTap,
              mutedForeground: theme.colors.mutedForeground,
              surface: theme.colors.card,
              border: theme.colors.border,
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
    required this.mutedForeground,
    required this.surface,
    required this.border,
    this.onPressed,
  });

  final DashboardUserProfile profile;
  final Color mutedForeground;
  final Color surface;
  final Color border;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final initials = profile.initials ??
        (profile.name.isEmpty ? '?' : profile.name.substring(0, 1));

    final content = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(9, 5, 12, 5),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (profile.avatarUrl != null)
            FAvatar(
              image: NetworkImage(profile.avatarUrl!),
              fallback: Text(initials),
            )
          else
            FAvatar.raw(child: Text(initials)),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (profile.subtitle != null)
                  Text(
                    profile.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      color: mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onPressed == null) return content;

    return FButton(
      variant: FButtonVariant.ghost,
      onPress: onPressed,
      child: content,
    );
  }
}
