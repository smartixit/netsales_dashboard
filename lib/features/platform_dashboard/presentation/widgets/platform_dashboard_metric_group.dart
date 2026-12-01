import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/widgets/dashboard_metrics/dashboard_metrics.dart';

class PlatformDashboardMetricGroup extends StatelessWidget {
  const PlatformDashboardMetricGroup({
    super.key,
    required this.title,
    required this.metrics,
  });

  final String title;
  final List<DashboardMetricData> metrics;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: theme.typography.body.md.copyWith(
            color: theme.colors.foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        DashboardMetricGrid(
          metrics: metrics,
          maximumColumns: 4,
          minimumCardWidth: 220,
          spacing: 16,
          runSpacing: 16,
        ),
      ],
    );
  }
}
