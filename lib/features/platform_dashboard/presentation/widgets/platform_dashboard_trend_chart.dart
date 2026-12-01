import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';

class PlatformDashboardTrendChart extends StatelessWidget {
  const PlatformDashboardTrendChart({
    super.key,
    required this.definition,
    required this.chartController,
    required this.showDataTable,
    required this.onToggleDataTable,
  });

  final ChartDefinition definition;
  final ChartController chartController;
  final bool showDataTable;
  final VoidCallback onToggleDataTable;

  @override
  Widget build(BuildContext context) => ChartCard(
    title: 'اتجاهات المنصة',
    description: 'سلاسل زمنية يعيدها الخادم وفق صلاحيات الحساب والفترة المحددة.',
    height: 330,
    state: definition.state,
    stateMessage: definition.stateMessage,
    stateDetails: definition.stateDetails,
    series: definition.series,
    chart: ChartRenderer(
      definition: definition,
      controller: chartController,
    ),
    chartController: chartController,
    showDataTable: showDataTable,
    onToggleDataTable: onToggleDataTable,
  );
}
