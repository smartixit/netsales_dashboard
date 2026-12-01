import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_section_container.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_features.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_state.dart';

class PlatformDashboardActivitySection extends StatelessWidget {
  const PlatformDashboardActivitySection({
    super.key,
    required this.source,
    required this.isEmpty,
  });

  final NetSalesDataGridSource<PlatformRecentActivityEntity> source;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    if (isEmpty) return const SizedBox.shrink();

    return PlatformDashboardSectionContainer(
      title: 'آخر النشاطات',
      children: [
        SizedBox(
          height: 360,
          child: AppDataGrid<PlatformRecentActivityEntity>(
            source: source,
            viewState: AppDataGridViewState.success,
            features: const AppDataGridFeatures(
              allowSorting: false,
              allowFiltering: false,
              allowSelection: false,
              allowColumnResizing: false,
              allowColumnDragging: false,
              rowHeight: 54,
              headerRowHeight: 48,
            ),
            emptyTitle: 'لا توجد نشاطات',
            emptyMessage: 'ستظهر أحدث نشاطات المنصة هنا.',
          ),
        ),
      ],
    );
  }
}
