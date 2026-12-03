import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_gradients.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';

@immutable
class DashboardPageHeaderMetric {
  const DashboardPageHeaderMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}

@immutable
class DashboardPageHeaderData {
  const DashboardPageHeaderData({
    required this.title,
    this.description,
    this.eyebrow = 'PLATFORM CONSOLE',
    this.icon,
    this.metrics = const [],
    this.actions = const [],
  });

  final String title;
  final String? description;
  final String eyebrow;
  final IconData? icon;
  final List<DashboardPageHeaderMetric> metrics;
  final List<Widget> actions;
}

class DashboardPageHeader extends StatelessWidget {
  const DashboardPageHeader({required this.data, super.key});

  final DashboardPageHeaderData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.entityEmerald(context),
        borderRadius: AppRadius.xxlRadius,
        border: Border.all(
          color: colors.executiveGoldAccent.withValues(alpha: 0.30),
        ),
        boxShadow: AppElevation.level3(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -48,
            top: -68,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1.5,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 42,
            bottom: -104,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.035),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final identity = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (data.icon != null) ...[
                          Icon(
                            data.icon,
                            color: colors.executiveGoldAccent,
                            size: 17,
                          ),
                          SizedBox(width: AppSpacing.xs),
                        ],
                        Flexible(
                          child: Text(
                            data.eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: colors.executiveGoldAccent,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      data.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.displaySmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    if (data.description != null) ...[
                      SizedBox(height: AppSpacing.xs),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Text(
                          data.description!,
                          style: AppTypography.bodyLarge.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ),
                    ],
                  ],
                );

                final metrics = Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: data.metrics
                      .map((metric) => _DashboardHeaderMetric(metric: metric))
                      .toList(growable: false),
                );

                final actions = Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.end,
                  children: data.actions,
                );

                final hasAside =
                    data.metrics.isNotEmpty || data.actions.isNotEmpty;
                if (constraints.maxWidth < 900 || !hasAside) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      identity,
                      if (data.metrics.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.lg),
                        metrics,
                      ],
                      if (data.actions.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.md),
                        actions,
                      ],
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: identity),
                    SizedBox(width: AppSpacing.xl),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (data.metrics.isNotEmpty) metrics,
                          if (data.actions.isNotEmpty) ...[
                            if (data.metrics.isNotEmpty)
                              SizedBox(height: AppSpacing.md),
                            actions,
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHeaderMetric extends StatelessWidget {
  const _DashboardHeaderMetric({required this.metric});

  final DashboardPageHeaderMetric metric;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 138),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.075),
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(metric.icon, color: colors.executiveGoldIcon, size: 18),
          SizedBox(height: AppSpacing.sm),
          Text(
            metric.value,
            style: AppTypography.displaySmall.copyWith(color: Colors.white),
          ),
          SizedBox(height: AppSpacing.xxs),
          Text(
            metric.label,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}
