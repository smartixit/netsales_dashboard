import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_button.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_features.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_pagination.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_state.dart';
import 'package:netsales_dashboard/widgets/data_grid/widgets/app_data_grid_column_chooser.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';

class PlatformNetworkQueuePane extends StatelessWidget {
  const PlatformNetworkQueuePane({
    required this.source,
    required this.networks,
    required this.selectedNetworkId,
    required this.searchQuery,
    required this.searchController,
    required this.onSearchChanged,
    required this.onToggleColumnVisibility,
    required this.onColumnsReordered,
    required this.isLoading,
    required this.errorMessage,
    required this.nextCursor,
    required this.previousCursor,
    required this.onSelectNetwork,
    required this.onRefresh,
    required this.onNextPage,
    required this.onPreviousPage,
    super.key,
  });

  final NetSalesDataGridSource<PlatformNetworkReviewEntity> source;
  final List<PlatformNetworkReviewEntity> networks;
  final int? selectedNetworkId;
  final String searchQuery;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onToggleColumnVisibility;
  final VoidCallback onColumnsReordered;
  final bool isLoading;
  final String? errorMessage;
  final String? nextCursor;
  final String? previousCursor;
  final ValueChanged<int> onSelectNetwork;
  final VoidCallback onRefresh;
  final Future<void> Function() onNextPage;
  final Future<void> Function() onPreviousPage;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selectedItems = networks
        .where((network) => network.id == selectedNetworkId)
        .toList(growable: false);
    final hasSearch = searchQuery.trim().isNotEmpty;
    final viewState = isLoading && networks.isEmpty
        ? AppDataGridViewState.loading
        : errorMessage != null && networks.isEmpty
            ? AppDataGridViewState.error
            : networks.isEmpty && hasSearch
                ? AppDataGridViewState.noResults
                : networks.isEmpty
                    ? AppDataGridViewState.empty
                    : AppDataGridViewState.success;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.xlRadius,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppElevation.level2(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (errorMessage != null && networks.isNotEmpty)
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تحديث قائمة الانتظار'),
                subtitle: Text(errorMessage!),
              ),
            ),
          if (isLoading && networks.isNotEmpty)
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: const CustomStateView.loading(
                presentation: CustomStatePresentation.banner,
                title: 'جارٍ تحديث نتائج البحث من الخادم…',
                icon: Icons.sync_rounded,
                showLoadingSkeleton: false,
              ),
            ),
          Expanded(
            child: AppDataGrid<PlatformNetworkReviewEntity>(
              source: source,
              headerActions: [
                _PlatformNetworkQueueToolbar(
                  searchController: searchController,
                  source: source,
                  isLoading: isLoading,
                  onSearchChanged: onSearchChanged,
                  onToggleColumnVisibility: onToggleColumnVisibility,
                  onRefresh: onRefresh,
                ),
              ],
              onColumnsReordered: onColumnsReordered,
              viewState: viewState,
              errorTitle: 'تعذر تحميل قائمة الانتظار',
              errorMessage: errorMessage ?? 'تعذر تحميل طلبات الشبكات.',
              onRetry: onRefresh,
              emptyTitle: 'قائمة الانتظار خالية',
              emptyMessage: hasSearch
                  ? 'لا توجد طلبات معلقة تطابق عبارة البحث الحالية.'
                  : 'لا توجد طلبات شبكات بانتظار المراجعة حالياً.',
              noResultsQuery: searchQuery,
              noResultsAction: () => onSearchChanged(''),
              features: const AppDataGridFeatures(
                dataMode: AppDataGridDataMode.local,
                allowSorting: true,
                allowMultiColumnSorting: true,
                allowTriStateSorting: true,
                allowFiltering: true,
                allowSelection: true,
                allowMultiSelection: false,
                allowColumnResizing: true,
                allowColumnDragging: true,
                allowEditing: false,
                allowGrouping: false,
                allowPullToRefresh: false,
                allowSwiping: false,
                highlightRowOnHover: true,
                rowHeight: 70,
                headerRowHeight: 50,
                showSortNumbers: true,
                showColumnHeaderIconOnHover: false,
                isScrollbarAlwaysShown: true,
              ),
              selectedItems: selectedItems,
              selectedCount: selectedItems.length,
              onSelectionChanged: (selected, deselected) {
                if (selected.isNotEmpty) {
                  onSelectNetwork(selected.first.id);
                }
              },
              pagination: AppDataGridPagination.cursorBased(
                hasPrevious: previousCursor != null,
                hasNext: nextCursor != null,
                isLoading: isLoading,
                onPrevious: onPreviousPage,
                onNext: onNextPage,
                pageLabel: 'طلبات المراجعة',
              ),
              mobileItemBuilder: (context, network) => _QueueNetworkTile(
                network: network,
                selected: network.id == selectedNetworkId,
                onTap: () => onSelectNetwork(network.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueNetworkTile extends StatelessWidget {
  const _QueueNetworkTile({
    required this.network,
    required this.selected,
    required this.onTap,
  });

  final PlatformNetworkReviewEntity network;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.08)
          : colors.surfaceContainerLow,
      borderRadius: AppRadius.lgRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgRadius,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgRadius,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: CustomCachedImage.logo(
                  url: network.logoUrl,
                  size: 46,
                  fallbackText: network.name.isEmpty
                      ? 'N'
                      : network.name.substring(0, 1),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            network.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        CustomStatusBadge.fromPresentation(
                          EnumPresentationRegistry.resolveNetworkStatus(
                            network.status,
                            serverLabel: network.statusLabel,
                          ),
                          isCompact: true,
                          showDot: true,
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      network.holderName ?? 'مالك الشبكة غير محدد',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            network.locationLabel.isEmpty
                                ? 'الموقع غير محدد'
                                : network.locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      network.createdAt ?? 'تاريخ الطلب غير متاح',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformNetworkQueueToolbar extends StatelessWidget {
  const _PlatformNetworkQueueToolbar({
    required this.searchController,
    required this.source,
    required this.isLoading,
    required this.onSearchChanged,
    required this.onToggleColumnVisibility,
    required this.onRefresh,
  });

  final TextEditingController searchController;
  final NetSalesDataGridSource<PlatformNetworkReviewEntity> source;
  final bool isLoading;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onToggleColumnVisibility;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        return Container(
          width: width,
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [colors.surfaceContainerLow, colors.surface],
            ),
            borderRadius: AppRadius.xlRadius,
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.85),
            ),
            boxShadow: AppElevation.level1(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.10),
                      borderRadius: AppRadius.mdRadius,
                    ),
                    child: Icon(
                      Icons.fact_check_outlined,
                      size: 17,
                      color: colors.primary,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'قائمة انتظار المراجعة',
                          style: AppTypography.labelLarge.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'اختر طلبًا لفتح ملفه واتخاذ قرار المنصة',
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppDataGridColumnChooser<PlatformNetworkReviewEntity>(
                    columns: source.columns
                        .where((column) => column.name != 'network')
                        .toList(growable: false),
                    onVisibilityChanged: onToggleColumnVisibility,
                  ),
                  CustomButton.icon(
                    icon: Icons.refresh_rounded,
                    tooltip: 'تحديث قائمة الانتظار',
                    size: AppButtonSize.small,
                    onPressed: isLoading ? null : onRefresh,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              Container(
                height: 46,
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  0,
                  AppSpacing.xs,
                  0,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ForuiTextFormField(
                        control: ForuiTextFieldControl.lifted(
                          value: searchController.value,
                          onChange: (value) => onSearchChanged(value.text),
                        ),
                        hint: 'اسم الشبكة أو المالك أو رقم التواصل',
                      ),
                    ),
                    if (searchController.text.isNotEmpty)
                      CustomButton.icon(
                        icon: Icons.close_rounded,
                        tooltip: 'مسح البحث',
                        size: AppButtonSize.small,
                        onPressed: () => onSearchChanged(''),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

