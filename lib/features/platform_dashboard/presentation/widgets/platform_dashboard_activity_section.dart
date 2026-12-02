import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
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
    return PlatformDashboardSectionContainer(
      title: 'سجل نشاطات المنصة',
      subtitle: 'أحدث العمليات المسجلة خلال الفترة المحددة.',
      children: isEmpty
          ? [
              Builder(
                builder: (context) {
                  final colors = context.colors;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 22,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          color: colors.onSurfaceVariant,
                          size: 20,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            'لا توجد نشاطات مسجلة خلال هذه الفترة.',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ]
          : [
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
