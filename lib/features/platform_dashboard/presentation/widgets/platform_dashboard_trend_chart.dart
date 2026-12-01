import 'package:flutter/widgets.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/widgets/charts/src/enums/chart_state.dart';
import 'package:netsales_dashboard/widgets/charts/src/models/chart_series.dart'
    as dashboard_chart;
import 'package:netsales_dashboard/widgets/charts/src/models/chart_data_point.dart'
    as dashboard_chart;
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
    final chartSeries = <dashboard_chart.ChartSeries>[
      dashboard_chart.ChartSeries(
        id: 'subscriptions',
        name: 'الاشتراكات',
        color: const Color(0xFF3B82F6),
        data: subscriptions
            .map((point) => dashboard_chart.ChartDataPoint(
                  x: point.label,
                  y: point.value,
                ))
            .toList(growable: false),
      ),
      dashboard_chart.ChartSeries(
        id: 'activity',
        name: 'النشاط التشغيلي',
        color: const Color(0xFF9CA3AF),
        data: activity
            .map((point) => dashboard_chart.ChartDataPoint(
                  x: point.label,
                  y: point.value,
                ))
            .toList(growable: false),
      ),
    ];

    return ChartCard(
      title: 'نظرة عامة على النشاط',
      description: 'الاتجاهات الزمنية الفعلية التي أعادها الخادم للفترة المحددة',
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
        ),
        primaryYAxis: const NumericAxis(
          minimum: 0,
          majorGridLines: MajorGridLines(width: .5),
        ),
        series: <CartesianSeries<PlatformTrendPointEntity, String>>[
          SplineAreaSeries<PlatformTrendPointEntity, String>(
            name: 'الاشتراكات',
            dataSource: subscriptions,
            xValueMapper: (point, _) => point.label,
            yValueMapper: (point, _) => point.value,
            borderColor: const Color(0xFF3B82F6),
            borderWidth: 2.4,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x553B82F6), Color(0x003B82F6)],
            ),
          ),
          SplineAreaSeries<PlatformTrendPointEntity, String>(
            name: 'النشاط التشغيلي',
            dataSource: activity,
            xValueMapper: (point, _) => point.label,
            yValueMapper: (point, _) => point.value,
            borderColor: const Color(0xFF9CA3AF),
            borderWidth: 2.2,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x559CA3AF), Color(0x009CA3AF)],
            ),
          ),
        ],
      ),
    );
  }
}
