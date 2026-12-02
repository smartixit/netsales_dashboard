import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_metric_view_data.dart';

class PlatformDashboardMetricGroup extends StatelessWidget {
  const PlatformDashboardMetricGroup({
    super.key,
    required this.title,
    required this.metrics,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<PlatformDashboardMetricViewData> metrics;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: AppTypography.caption.fontSize,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              '${metrics.length} مؤشرات',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: AppTypography.caption.fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1220
                ? 4
                : constraints.maxWidth >= 850
                    ? 3
                    : constraints.maxWidth >= 540
                        ? 2
                        : 1;
            const spacing = 13.0;
            final itemWidth =
                (constraints.maxWidth - (spacing * (columns - 1))) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (var index = 0; index < metrics.length; index++)
                  SizedBox(
                    width: itemWidth,
                    child: _MetricCard(
                      metric: metrics[index],
                      accent: index.isEven ? colors.primary : colors.tertiary,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.metric,
    required this.accent,
  });

  final PlatformDashboardMetricViewData metric;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(minHeight: 148),
      padding: const EdgeInsetsDirectional.fromSTEB(17, 15, 17, 16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  metric.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (metric.unit != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    metric.unit!,
                    style: TextStyle(
                      color: accent,
                      fontSize: AppTypography.caption.fontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    size: 15,
                    color: accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            metric.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: metric.unit == null ? 29 : 25,
              fontWeight: FontWeight.w800,
              height: 1.05,
              letterSpacing: -0.45,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            metric.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: AppTypography.caption.fontSize,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
