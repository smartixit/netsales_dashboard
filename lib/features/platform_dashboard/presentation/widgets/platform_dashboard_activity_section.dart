import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_activity_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_section_container.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_button.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_features.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_state.dart';

class PlatformDashboardActivitySection extends StatelessWidget {
  const PlatformDashboardActivitySection({
    super.key,
    required this.source,
    required this.isEmpty,
    required this.totalCount,
    required this.moduleCount,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.selectedActivity,
    required this.onActivitySelected,
    required this.onClearSelection,
  });

  final NetSalesDataGridSource<PlatformRecentActivityEntity> source;
  final bool isEmpty;
  final int totalCount;
  final int moduleCount;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final PlatformRecentActivityEntity? selectedActivity;
  final ValueChanged<PlatformRecentActivityEntity> onActivitySelected;
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasSearch = searchQuery.trim().isNotEmpty;
    final viewState = isEmpty && !hasSearch
        ? AppDataGridViewState.empty
        : source.items.isEmpty
            ? AppDataGridViewState.noResults
            : AppDataGridViewState.success;

    return PlatformDashboardSectionContainer(
      title: 'سجل نشاطات المنصة',
      subtitle:
          'استعرض العمليات بحسب وصفها ووحدتها ومنفّذها ومصدرها، وافتح أي سجل لعرض تفاصيله.',
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _ActivitySummaryPill(
              icon: Icons.receipt_long_rounded,
              label: 'السجلات المستلمة',
              value: totalCount.toString(),
            ),
            _ActivitySummaryPill(
              icon: Icons.filter_alt_rounded,
              label: 'نتائج البحث',
              value: source.items.length.toString(),
            ),
            _ActivitySummaryPill(
              icon: Icons.grid_view_rounded,
              label: 'الوحدات في السجل',
              value: moduleCount.toString(),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 430,
          child: AppDataGrid<PlatformRecentActivityEntity>(
            source: source,
            viewState: viewState,
            searchController: searchController,
            searchHint: 'ابحث بالعملية أو الوحدة أو المنفّذ أو رقم الكيان...',
            onSearchChanged: onSearchChanged,
            onClearSearch: onClearSearch,
            noResultsQuery: searchQuery,
            noResultsAction: onClearSearch,
            features: const AppDataGridFeatures(
              allowSorting: true,
              allowMultiColumnSorting: false,
              allowTriStateSorting: true,
              allowFiltering: true,
              allowSelection: true,
              allowMultiSelection: false,
              allowColumnResizing: true,
              onColumnResizeStart: (details) =>
                  details.column.columnName != 'activity',
              allowColumnDragging: false,
              rowHeight: 70,
              headerRowHeight: 50,
              highlightRowOnHover: true,
              showSortNumbers: false,
            ),
            selectedItems: selectedActivity == null
                ? const <PlatformRecentActivityEntity>[]
                : [selectedActivity!],
            selectedCount: selectedActivity == null ? 0 : 1,
            onSelectionChanged: (selected, deselected) {
              if (selected.isNotEmpty) {
                onActivitySelected(selected.first);
              } else if (deselected.isNotEmpty) {
                onClearSelection();
              }
            },
            emptyTitle: 'لا توجد نشاطات في هذه الفترة',
            emptyMessage:
                'سيظهر هنا سجل العمليات الذي يعيده الخادم للفترة المحددة.',
          ),
        ),
        if (selectedActivity != null) ...[
          const SizedBox(height: 14),
          _ActivityDetailInspector(
            activity: selectedActivity!,
            onClose: onClearSelection,
          ),
        ],
        const SizedBox(height: 4),
        Text(
          'يعرض هذا القسم السجلات التي أعادها الخادم للفترة المحددة؛ البحث والفرز والتصفية هنا على السجلات المحمّلة فقط.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: AppTypography.caption.fontSize,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ActivitySummaryPill extends StatelessWidget {
  const _ActivitySummaryPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colors.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: AppTypography.caption.fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityDetailInspector extends StatelessWidget {
  const _ActivityDetailInspector({
    required this.activity,
    required this.onClose,
  });

  final PlatformRecentActivityEntity activity;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.manage_search_rounded,
                  size: 18,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تفاصيل العملية',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'معرّف السجل #${activity.id}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: AppTypography.caption.fontSize,
                      ),
                    ),
                  ],
                ),
              ),
              CustomButton.icon(
                icon: Icons.close_rounded,
                tooltip: 'إغلاق التفاصيل',
                size: AppButtonSize.small,
                onPressed: onClose,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            PlatformDashboardActivityFormatter.activityTitle(activity.title),
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ActivityDetailItem(
                label: 'الكيان المرتبط',
                value: PlatformDashboardActivityFormatter.entityReference(activity),
                icon: Icons.dataset_linked_rounded,
              ),
              _ActivityDetailItem(
                label: 'الوحدة',
                value: PlatformDashboardActivityFormatter.moduleLabel(activity.module),
                icon: Icons.grid_view_rounded,
              ),
              _ActivityDetailItem(
                label: 'المنفّذ',
                value: PlatformDashboardActivityFormatter.actorLabel(activity.actorName),
                icon: Icons.person_outline_rounded,
              ),
              _ActivityDetailItem(
                label: 'مصدر العملية',
                value: PlatformDashboardActivityFormatter.sourceLabel(activity.source),
                icon: Icons.hub_outlined,
              ),
              _ActivityDetailItem(
                label: 'وقت التنفيذ',
                value: PlatformDashboardDateFormatter.format(
                  activity.occurredAt,
                  fallback: 'غير مسجل',
                ),
                icon: Icons.schedule_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityDetailItem extends StatelessWidget {
  const _ActivityDetailItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 170, maxWidth: 270),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: colors.onSurfaceVariant),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: AppTypography.caption.fontSize,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: AppTypography.caption.fontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
