import 'package:flutter/widgets.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/widgets/charts/src/enums/chart_state.dart';
import 'package:netsales_dashboard/widgets/charts/src/models/chart_series.dart'
    as dashboard_chart;
import 'package:netsales_dashboard/widgets/charts/src/models/chart_data_point.dart'
    as dashboard_chart;
import 'package:netsales_dashboard/widgets/charts/src/theme/charts_theme.dart';
import 'package:netsales_dashboard/widgets/charts/src/widgets/chart_card.dart';

class PlatformDashboardTrendChart extends StatelessWidget {
  const PlatformDashboardTrendChart({
    super.key,
    required this.overview,
  });

  final PlatformDashboardOverviewEntity overview;

  @override
  Widget build(BuildContext context) {
    final subscriptions = overview.charts.subscriptionTrend;
    final activity = overview.charts.operationalActivity;
    final hasData = subscriptions.isNotEmpty || activity.isNotEmpty;
    final chartTheme = ChartsTheme.of(context);
    final subscriptionColor = chartTheme.primary;
    final activityColor = chartTheme.palette[1];
    final activitySource = overview.recentActivity.isEmpty
        ? null
        : overview.recentActivity.first.source;
    final activityLabel = switch (activitySource) {
      'support_ticket' => 'تذاكر الدعم',
      'system_log' => 'سجلات النظام',
      _ => 'النشاط التشغيلي',
    };

    final chartSeries = <dashboard_chart.ChartSeries>[
      dashboard_chart.ChartSeries(
        id: 'subscriptions',
        name: 'اشتراكات جديدة',
        color: subscriptionColor,
        data: subscriptions
            .map(
              (point) => dashboard_chart.ChartDataPoint(
                x: point.label,
                y: point.value,
              ),
            )
            .toList(growable: false),
      ),
      dashboard_chart.ChartSeries(
        id: 'activity',
        name: activityLabel,
        color: activityColor,
        data: activity
            .map(
              (point) => dashboard_chart.ChartDataPoint(
                x: point.label,
                y: point.value,
              ),
            )
            .toList(growable: false),
      ),
    ];

    return ChartCard(
      title: 'اتجاهات المنصة',
      description:
          'عدد الاشتراكات الجديدة و$activityLabel ضمن الفترة المحددة',
      height: 330,
      state: hasData ? ChartState.data : ChartState.empty,
      stateMessage: 'لا توجد بيانات للفترة المحددة',
      series: chartSeries,
      chart: SfCartesianChart(
        plotAreaBorderWidth: 0,
        legend: const Legend(isVisible: true, position: LegendPosition.bottom),
        tooltipBehavior: TooltipBehavior(enable: true),
        primaryXAxis: const CategoryAxis(
          majorGridLines: MajorGridLines(width: 0),
          labelRotation: -35,
        ),
        primaryYAxis: const NumericAxis(
          minimum: 0,
          majorGridLines: MajorGridLines(width: .5),
        ),
        series: <CartesianSeries<PlatformTrendPointEntity, String>>[
          SplineAreaSeries<PlatformTrendPointEntity, String>(
            name: 'اشتراكات جديدة',
            dataSource: subscriptions,
            xValueMapper: (point, _) => point.label,
            yValueMapper: (point, _) => point.value,
            borderColor: subscriptionColor,
            borderWidth: 2.4,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                subscriptionColor.withValues(alpha: 0.30),
                subscriptionColor.withValues(alpha: 0),
              ],
            ),
          ),
          SplineAreaSeries<PlatformTrendPointEntity, String>(
            name: activityLabel,
            dataSource: activity,
            xValueMapper: (point, _) => point.label,
            yValueMapper: (point, _) => point.value,
            borderColor: activityColor,
            borderWidth: 2.2,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                activityColor.withValues(alpha: 0.24),
                activityColor.withValues(alpha: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
