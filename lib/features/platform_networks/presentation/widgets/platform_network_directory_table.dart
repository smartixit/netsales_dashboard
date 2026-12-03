import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_features.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_pagination.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_state.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_edit_dialog.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_action_menus.dart';

class PlatformNetworkDirectoryTable extends StatelessWidget {
  const PlatformNetworkDirectoryTable({
    required this.data,
    required this.callbacks,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    data.gridSource.configureActions(
      onOpen: data.isTrashView ? null : callbacks.onOpenNetwork,
      onStatus: !data.isTrashView && data.canChangeNetworkStatus
          ? callbacks.onNetworkStatusRequested
          : null,
      onEdit: !data.isTrashView && data.canEditNetwork
          ? (network) async {
              final fields = await showPlatformNetworkEditDialog(
                context,
                network,
              );
              if (context.mounted && fields != null) {
                callbacks.onNetworkEditRequested(network, fields);
              }
            }
          : null,
      onDelete: !data.isTrashView && data.canDeleteNetwork
          ? callbacks.onNetworkDeleteRequested
          : null,
      onRestore: data.isTrashView && data.canRestoreNetwork
          ? callbacks.onRestoreNetwork
          : null,
      trashView: data.isTrashView,
    );
    final hasFilters = data.searchInput.text.trim().isNotEmpty ||
        (!data.isTrashView && data.statusFilter != null);
    final gridHeight = (MediaQuery.sizeOf(context).height * 0.58)
        .clamp(460.0, 700.0)
        .toDouble();
    final showGridRefreshState = data.isLoading && !data.isEmpty;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.xs,
          end: AppSpacing.xs,
          top: AppSpacing.xs,
          bottom: AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            if (data.membersOperationMessage != null) ...[
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                title: const Text('تم تنفيذ الإجراء الإداري'),
                subtitle: Text(data.membersOperationMessage!),
              ),
            ],
            if (data.membersOperationError != null) ...[
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تنفيذ الإجراء الإداري'),
                subtitle: Text(data.membersOperationError!),
              ),
            ],
            if (data.errorMessage != null && !data.isEmpty) ...[
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تحديث نتائج الدليل'),
                subtitle: Text(data.errorMessage!),
              ),
            ],
            SizedBox(height: AppSpacing.xl),
            ForuiCard(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final searchField = ForuiTextFormField(
                      control: ForuiTextFieldControl.lifted(
                        value: data.searchInput,
                        onChange: callbacks.onSearchChanged,
                      ),
                      hint: 'بحث باسم الشبكة أو المالك أو الهاتف أو البريد',
                    );

                    final actions = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Tooltip(
                          message: 'تحديث الدليل',
                          child: ForuiButton(
                            size: .sm,
                            variant: ForuiButtonVariant.outline,
                            onPress: data.isLoading ? null : callbacks.onRefresh,
                            child: const Icon(Icons.refresh_rounded, size: 17),
                          ),
                        ),
                        if (hasFilters) ...[
                          SizedBox(width: AppSpacing.xs),
                          Tooltip(
                            message: 'مسح جميع المرشحات',
                            child: ForuiButton(
                              size: .sm,
                              variant: ForuiButtonVariant.ghost,
                              onPress: callbacks.onClearFilters,
                              child: const Icon(
                                Icons.filter_alt_off_rounded,
                                size: 17,
                              ),
                            ),
                          ),
                        ],
                      ],
                    );

                    if (data.isTrashView || constraints.maxWidth < 1080) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(child: searchField),
                              SizedBox(width: AppSpacing.sm),
                              if (data.isLoading &&
                                  data.currentPageCount > 0) ...[
                                const SizedBox.square(
                                  dimension: 18,
                                  child: ForuiCircularProgress(),
                                ),
                                SizedBox(width: AppSpacing.xs),
                              ],
                              actions,
                            ],
                          ),
                          if (!data.isTrashView) ...[
                            SizedBox(height: AppSpacing.md),
                            _NetworkStatusFilters(
                              selected: data.statusFilter,
                              onChanged: callbacks.onStatusChanged,
                            ),
                          ],
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 4, child: searchField),
                        SizedBox(width: AppSpacing.md),
                        Expanded(
                          flex: 7,
                          child: _NetworkStatusFilters(
                            selected: data.statusFilter,
                            onChanged: callbacks.onStatusChanged,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        if (data.isLoading && data.currentPageCount > 0) ...[
                          const SizedBox.square(
                            dimension: 18,
                            child: ForuiCircularProgress(),
                          ),
                          SizedBox(width: AppSpacing.xs),
                        ],
                        actions,
                      ],
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Container(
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
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.isTrashView ? 'سلة المحذوفات' : 'سجل الكيانات',
                                style: AppTypography.headlineSmall.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                              SizedBox(height: AppSpacing.xxs),
                              Text(
                                data.isTrashView
                                    ? 'استعد الشبكة لإعادتها إلى الدليل النشط؛ لا يؤدي ذلك إلى تغيير حالتها التشغيلية.'
                                    : 'تظهر تفاصيل الشبكة وعلاقاتها التشغيلية عند فتح السجل.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _PageCountBadge(count: data.currentPageCount),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  if (showGridRefreshState)
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        0,
                      ),
                      child: const CustomStateView.loading(
                        presentation: CustomStatePresentation.banner,
                        title: 'جارٍ تطبيق البحث والمرشحات على الخادم…',
                        icon: Icons.sync_rounded,
                        showLoadingSkeleton: false,
                      ),
                    ),
                  SizedBox(
                    height: gridHeight - (showGridRefreshState ? 48 : 0),
                    child: AppDataGrid<PlatformNetworkDirectoryEntity>(
                      source: data.gridSource,
                      viewState: data.isLoading && data.isEmpty
                          ? AppDataGridViewState.loading
                          : data.errorMessage != null && data.isEmpty
                              ? AppDataGridViewState.error
                              : data.isEmpty && hasFilters
                                  ? AppDataGridViewState.noResults
                                  : data.isEmpty
                                      ? AppDataGridViewState.empty
                                      : AppDataGridViewState.success,
                      errorMessage: data.errorMessage ??
                          'تعذر تحميل سجل الشبكات. أعد المحاولة.',
                      onRetry: callbacks.onRetry,
                      emptyTitle: data.isTrashView ? 'سلة المحذوفات فارغة' : 'لا توجد شبكات مسجلة',
                      emptyMessage: data.isTrashView
                          ? 'لن تظهر هنا إلا الشبكات التي نُقلت إلى الحذف المؤقت.'
                          : 'سيظهر سجل الشبكات هنا عند توفر كيانات مسجلة في المنصة.',
                      emptyActionLabel: hasFilters ? 'مسح معايير البحث' : null,
                      onEmptyAction: hasFilters ? callbacks.onClearFilters : null,
                      noResultsQuery: data.searchInput.text.isEmpty
                          ? _statusLabel(data.statusFilter)
                          : data.searchInput.text,
                      noResultsAction: callbacks.onClearFilters,
                      features: const AppDataGridFeatures(
                        dataMode: AppDataGridDataMode.remote,
                        allowSorting: false,
                        allowMultiColumnSorting: false,
                        allowFiltering: false,
                        allowSelection: false,
                        allowMultiSelection: false,
                        allowColumnResizing: true,
                        allowColumnDragging: true,
                        allowEditing: false,
                        allowGrouping: false,
                        allowPullToRefresh: false,
                        allowSwiping: false,
                        highlightRowOnHover: true,
                        rowHeight: 72,
                        headerRowHeight: 54,
                      ),
                      pagination: AppDataGridPagination.cursorBased(
                        hasPrevious: data.previousCursor != null,
                        hasNext: data.nextCursor != null,
                        isLoading: data.isLoading,
                        onPrevious: callbacks.onPreviousPage,
                        onNext: callbacks.onNextPage,
                        pageLabel: 'تصفح سجل الشبكات',
                      ),
                      onCellTap: data.isTrashView ? null : callbacks.onNetworkCellTap,
                      mobileItemBuilder: (context, network) =>
                          _NetworkMobileTile(
                            network: network,
                            onTap: data.isTrashView ? () {} : () => callbacks.onOpenNetwork(network),
                            actions: data.isTrashView
                                ? PlatformNetworkRowActionsMenu(
                                    onRestore: () async =>
                                        data.gridSource.onRestoreRequested?.call(network),
                                    canEdit: false,
                                    canDelete: false,
                                    canRestore: data.gridSource.onRestoreRequested != null,
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      PlatformNetworkStatusActionMenu(
                                        network: network,
                                        availableStatuses:
                                            data.gridSource.onStatusRequested == null
                                                ? const []
                                                : data.gridSource.availableTransitionsFor(network),
                                        onStatusChanged: (status, reason) =>
                                            data.gridSource.onStatusRequested?.call(
                                              network,
                                              status,
                                              reason,
                                            ),
                                      ),
                                      PlatformNetworkRowActionsMenu(
                                        onOpen: () => callbacks.onOpenNetwork(network),
                                        onEdit: () async =>
                                            data.gridSource.onEditRequested?.call(network),
                                        onDelete: () async =>
                                            data.gridSource.onDeleteRequested?.call(network),
                                        canEdit: data.gridSource.onEditRequested != null,
                                        canDelete: data.gridSource.onDeleteRequested != null,
                                        canRestore: false,
                                      ),
                                    ],
                                  ),
                          ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: colors.onSurfaceVariant,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'النقر على أي صف يفتح ملف الشبكة، بما في ذلك بيانات القرار والارتباطات والاتفاقيات والأحداث المتاحة لصلاحيات حسابك.',
                            style: AppTypography.caption.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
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

  static String _statusLabel(String? status) => switch (status) {
    'ACTIVE' => 'نشطة',
    'INACTIVE' => 'غير نشطة',
    'PENDING' => 'قيد المراجعة',
    'REJECTED' => 'مرفوضة',
    'BANNED' => 'محظورة',
    _ => 'كل الحالات',
  };
}

class _NetworkStatusFilters extends StatelessWidget {
  const _NetworkStatusFilters({
    required this.selected,
    required this.onChanged,
  });

  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final statuses = NetworkStatus.values
        .where((status) => status.isKnown)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'الحالة التشغيلية',
          style: AppTypography.labelSmall.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ForuiButton(
                size: .sm,
                variant: selected == null
                    ? ForuiButtonVariant.primary
                    : ForuiButtonVariant.outline,
                onPress: () => onChanged(null),
                child: const Text('الكل'),
              ),
              SizedBox(width: AppSpacing.xs),
              ...statuses.map((status) {
                final presentation =
                    EnumPresentationRegistry.resolveNetworkStatus(status);
                final active = selected == status.wireValue;
                return Padding(
                  padding: EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: ForuiButton(
                    size: .sm,
                    variant: active
                        ? ForuiButtonVariant.primary
                        : ForuiButtonVariant.outline,
                    onPress: () => onChanged(status.wireValue),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(presentation.icon, size: 13),
                        SizedBox(width: AppSpacing.xs),
                        Text(presentation.label),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _PageCountBadge extends StatelessWidget {
  const _PageCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsetsDirectional.fromSTEB(
      AppSpacing.md,
      AppSpacing.xs,
      AppSpacing.md,
      AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.09),
      borderRadius: AppRadius.fullRadius,
      border: Border.all(
        color: context.colors.primary.withValues(alpha: 0.22),
      ),
    ),
    child: Text(
      '$count سجل ظاهر',
      style: AppTypography.labelSmall.copyWith(
        color: context.colors.primary,
      ),
    ),
  );
}

class _NetworkMobileTile extends StatelessWidget {
  const _NetworkMobileTile({
    required this.network,
    required this.onTap,
    required this.actions,
  });

  final PlatformNetworkDirectoryEntity network;
  final VoidCallback onTap;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.lgRadius,
        child: InkWell(
          borderRadius: AppRadius.lgRadius,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: CustomCachedImage.logo(
                    url: network.logoUrl,
                    size: 48,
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
                      Text(
                        network.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        network.holderName ?? 'المالك غير محدد',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      if (network.phoneNumber?.isNotEmpty == true) ...[
                        SizedBox(height: AppSpacing.xxs),
                        Text(
                          network.phoneNumber!,
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                CustomStatusBadge.fromPresentation(
                  EnumPresentationRegistry.resolveNetworkStatus(
                    NetworkStatus.fromWire(network.status),
                    serverLabel: network.statusLabel,
                  ),
                  isCompact: true,
                ),
                SizedBox(width: AppSpacing.xs),
                actions,
                SizedBox(width: AppSpacing.xs),
                Icon(
                  Icons.chevron_left_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
