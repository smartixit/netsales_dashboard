import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';

class PlatformDashboardTrendChart extends StatelessWidget {
  const PlatformDashboardTrendChart({
    super.key,
    required this.definition,
    required this.chartController,
    required this.chartBoundaryKey,
    required this.showDataTable,
    required this.onToggleDataTable,
    required this.onExportPng,
    required this.onExportPdf,
    required this.onExportCsv,
    required this.onSharePng,
    required this.onSharePdf,
    required this.onShareCsv,
    required this.exportMessage,
    required this.exportError,
  });

  final ChartDefinition definition;
  final ChartController chartController;
  final GlobalKey chartBoundaryKey;
  final bool showDataTable;
  final VoidCallback onToggleDataTable;
  final VoidCallback? onExportPng;
  final VoidCallback? onExportPdf;
  final VoidCallback? onExportCsv;
  final VoidCallback? onSharePng;
  final VoidCallback? onSharePdf;
  final VoidCallback? onShareCsv;
  final String? exportMessage;
  final String? exportError;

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
    chartController: showDataTable ? null : chartController,
    chartBoundaryKey: chartBoundaryKey,
    showDataTable: showDataTable,
    onToggleDataTable: onToggleDataTable,
    onExportPng: onExportPng,
    onExportPdf: onExportPdf,
    onExportCsv: onExportCsv,
    onSharePng: onSharePng,
    onSharePdf: onSharePdf,
    onShareCsv: onShareCsv,
    footer: exportError != null
        ? ForuiAlert(
            variant: ForuiAlertVariant.destructive,
            title: const Text('تعذر التصدير أو المشاركة'),
            subtitle: Text(exportError!),
          )
        : exportMessage != null
            ? ForuiAlert(
                title: const Text('تم تنفيذ العملية'),
                subtitle: Text(exportMessage!),
              )
            : null,
  );
}
