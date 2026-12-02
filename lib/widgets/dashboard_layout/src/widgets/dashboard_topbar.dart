import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colors;

    return Container(
      height: height,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border(
          bottom: BorderSide(
            color: theme.colors.border.withValues(alpha: 0.72),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.emeraldDeep.withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 4),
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
                color: theme.colors.card,
                border: Border.all(
                  color: theme.colors.border.withValues(alpha: 0.82),
                ),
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
              color: theme.colors.border.withValues(alpha: 0.78),
            ),
            const SizedBox(width: 18),
            _ProfileSummary(profile: profile!, onPressed: onProfileTap),
          ],
        ],
      ),
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile, this.onPressed});

  final DashboardUserProfile profile;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final initials = profile.initials ??
        (profile.name.isEmpty ? '?' : profile.name.substring(0, 1));

    final avatar = Container(
      width: 42,
      height: 42,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: theme.colors.primary.withValues(alpha: 0.36),
          width: 1.2,
        ),
      ),
      child: profile.avatarUrl != null
          ? FAvatar(
              image: NetworkImage(profile.avatarUrl!),
              fallback: Text(initials),
            )
          : FAvatar.raw(child: Text(initials)),
    );

    final content = Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          avatar,
          const SizedBox(width: 11),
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
