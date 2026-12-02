import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_metric_view_data.dart';

class PlatformDashboardMetricGroup extends StatelessWidget {
  const PlatformDashboardMetricGroup({
    super.key,
    required this.title,
    required this.metrics,
  });

  final String title;
  final List<PlatformDashboardMetricViewData> metrics;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: context.theme.typography.body.md.copyWith(
            color: context.theme.colors.foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: metrics
              .map(
                (metric) => SizedBox(
                  width: 248,
                  child: ForuiCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  metric.title,
                                  style: context.theme.typography.body.sm.copyWith(
                                    color: context.theme.colors.mutedForeground,
                                  ),
                                ),
                              ),
                              if (metric.unit != null)
                                ForuiBadge(child: Text(metric.unit!)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            metric.value,
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            metric.description,
                            style: context.theme.typography.body.xs.copyWith(
                              color: context.theme.colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}
