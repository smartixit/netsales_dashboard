import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_activity_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';

enum PlatformDashboardActivityCellKind {
  activity,
  module,
  actor,
  source,
  timestamp,
}

/// Purpose-built cell treatments for the platform activity ledger.
class PlatformDashboardActivityCell extends StatelessWidget {
  const PlatformDashboardActivityCell({
    super.key,
    required this.activity,
    required this.kind,
  });

  final PlatformRecentActivityEntity activity;
  final PlatformDashboardActivityCellKind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
    PlatformDashboardActivityCellKind.activity =>
      _ActivityOperationCell(activity: activity),
    PlatformDashboardActivityCellKind.module =>
      _ActivityModuleCell(activity: activity),
    PlatformDashboardActivityCellKind.actor =>
      _ActivityActorCell(activity: activity),
    PlatformDashboardActivityCellKind.source =>
      _ActivitySourceCell(activity: activity),
    PlatformDashboardActivityCellKind.timestamp =>
      _ActivityTimestampCell(activity: activity),
  };
}

class _ActivityOperationCell extends StatelessWidget {
  const _ActivityOperationCell({required this.activity});

  final PlatformRecentActivityEntity activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final entityType = activity.entityType.toLowerCase();
    final icon = switch (entityType) {
      'network' || 'networks' => Icons.hub_rounded,
      'pos' || 'point_of_sale' || 'points_of_sale' =>
        Icons.point_of_sale,
      'subscription' => Icons.autorenew_rounded,
      'invoice' || 'payment' => Icons.receipt_long_rounded,
      'user' => Icons.person_outline_rounded,
      'support_ticket' || 'ticket' => Icons.support_agent_rounded,
      _ => Icons.bolt_rounded,
    };
    final hasReference =
        activity.entityType.trim().isNotEmpty || activity.entityId != null;

    return Row(
      children: [
        Container(
          width: AppSpacing.xxxl,
          height: AppSpacing.xxxl,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.09),
            borderRadius: AppRadius.smRadius,
          ),
          child: Icon(icon, size: 16, color: colors.primary),
        ),
        AppSpacing.hSm,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PlatformDashboardActivityFormatter.activityTitle(
                  activity.title,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: AppTypography.bodySmall.fontSize,
                  fontWeight: AppTypography.bold,
                ),
              ),
              if (hasReference) ...[
                AppSpacing.vXxs,
                Text(
                  PlatformDashboardActivityFormatter.entityReference(
                    activity,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: AppTypography.caption.fontSize,
                    fontWeight: AppTypography.medium,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityModuleCell extends StatelessWidget {
  const _ActivityModuleCell({required this.activity});

  final PlatformRecentActivityEntity activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final module = activity.module.toLowerCase();
    final icon = switch (module) {
      'network' || 'networks' || 'platform_networks' => Icons.hub_outlined,
      'pos' || 'point_of_sale' || 'points_of_sale' => Icons.point_of_sale,
      'subscription' || 'subscriptions' => Icons.autorenew_rounded,
      'billing' || 'invoices' => Icons.receipt_long_outlined,
      'support' || 'support_tickets' => Icons.support_agent_outlined,
      _ => Icons.grid_view_rounded,
    };

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.smRadius,
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colors.primary),
          AppSpacing.hXs,
          Flexible(
            child: Text(
              PlatformDashboardActivityFormatter.moduleLabel(
                activity.module,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: AppTypography.labelSmall.fontSize,
                fontWeight: AppTypography.semiBold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityActorCell extends StatelessWidget {
  const _ActivityActorCell({required this.activity});

  final PlatformRecentActivityEntity activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final actor = activity.actorName?.trim() ?? '';
    return Row(
      children: [
        if (actor.isEmpty)
          Container(
            width: AppSpacing.xxl,
            height: AppSpacing.xxl,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: 14,
              color: colors.onSurfaceVariant,
            ),
          )
        else
          CircleAvatar(
            radius: AppRadius.md,
            backgroundColor: colors.secondary.withValues(alpha: 0.14),
            child: Text(
              actor.substring(0, 1),
              style: TextStyle(
                color: colors.secondary,
                fontSize: AppTypography.labelSmall.fontSize,
                fontWeight: AppTypography.extraBold,
              ),
            ),
          ),
        AppSpacing.hSm,
        Expanded(
          child: Text(
            PlatformDashboardActivityFormatter.actorLabel(activity.actorName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: AppTypography.bodySmall.fontSize,
              fontWeight: AppTypography.semiBold,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivitySourceCell extends StatelessWidget {
  const _ActivitySourceCell({required this.activity});

  final PlatformRecentActivityEntity activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final source = activity.source.toLowerCase();
    final isAutomated = const {
      'scheduled_task',
      'scheduler',
      'console',
      'worker',
    }.contains(source);
    final color = isAutomated ? colors.warning : colors.info;
    final icon = switch (source) {
      'system_log' || 'audit_log' => Icons.policy_outlined,
      'mobile_app' => Icons.phone_android_rounded,
      'scheduled_task' || 'scheduler' => Icons.schedule_rounded,
      'console' || 'worker' => Icons.settings_suggest_outlined,
      _ => Icons.hub_outlined,
    };

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.xs,
        ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: AppRadius.smRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          AppSpacing.hXs,
          Flexible(
            child: Text(
              PlatformDashboardActivityFormatter.sourceLabel(
                activity.source,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: AppTypography.caption.fontSize,
                fontWeight: AppTypography.semiBold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTimestampCell extends StatelessWidget {
  const _ActivityTimestampCell({required this.activity});

  final PlatformRecentActivityEntity activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final formatted = PlatformDashboardDateFormatter.format(
      activity.occurredAt,
      fallback: 'غير مسجل',
    );
    final parts = formatted.split(' ');

    return Row(
      children: [
        Icon(
          Icons.schedule_rounded,
          size: 15,
          color: colors.onSurfaceVariant,
        ),
        AppSpacing.hSm,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                parts.first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: AppTypography.labelSmall.fontSize,
                  fontWeight: AppTypography.bold,
                ),
              ),
              if (parts.length > 1) ...[
                AppSpacing.vXxs,
                Text(
                  parts[1],
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: AppTypography.caption.fontSize,
                    fontWeight: AppTypography.medium,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
