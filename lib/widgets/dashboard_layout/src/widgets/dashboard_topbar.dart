import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_assets/forui_assets.dart';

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
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          if (search != null) Expanded(child: search!) else const Spacer(),
          if (notifications case final notification?) notification,
          ...?actions,
          if (profile != null) ...[
            const SizedBox(width: 12),
            FButton(
              variant: FButtonVariant.ghost,
              onPress: onProfileTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (profile!.avatarUrl != null)
                    FAvatar(
                      image: NetworkImage(profile!.avatarUrl!),
                      fallback: Text(
                        profile!.initials ??
                            (profile!.name.isEmpty
                                ? '?'
                                : profile!.name.substring(0, 1)),
                      ),
                    )
                  else
                    FAvatar.raw(
                      child: Text(
                        profile!.initials ??
                            (profile!.name.isEmpty
                                ? '?'
                                : profile!.name.substring(0, 1)),
                      ),
                    ),
                  const SizedBox(width: 9),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (profile!.subtitle != null)
                          Text(
                            profile!.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(FLucideIcons.chevronDown, size: 16),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
