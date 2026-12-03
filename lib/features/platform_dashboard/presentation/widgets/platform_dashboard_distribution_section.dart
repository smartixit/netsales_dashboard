import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';

class PlatformDashboardDistributionSection extends StatelessWidget {
  const PlatformDashboardDistributionSection({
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
    title: 'توزيع حالات الكيانات',
    description: 'مقارنة أعداد حالات الشبكات ونقاط البيع كما أعادها الخادم.',
    height: 260,
    state: definition.state,
    stateMessage: definition.stateMessage,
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
