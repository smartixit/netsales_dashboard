import 'package:flutter/gestures.dart';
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
import 'package:netsales_dashboard/widgets/data_grid/widgets/app_data_grid_column_chooser.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_button.dart';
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
                        title: 'جارٍ تحديث نتائج الدليل وفق معايير البحث والحالة…',
                        icon: Icons.sync_rounded,
                        showLoadingSkeleton: false,
                      ),
                    ),
                  SizedBox(
                    height: gridHeight - (showGridRefreshState ? 48 : 0),
                    child: AppDataGrid<PlatformNetworkDirectoryEntity>(
                      source: data.gridSource,
                      headerActions: [
                        _NetworkDirectoryToolbar(
                          data: data,
                          callbacks: callbacks,
                        ),
                      ],
                      onColumnsReordered: callbacks.onColumnsReordered,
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
                      emptyTitle: data.isTrashView
                          ? 'سلة المحذوفات فارغة'
                          : 'لا توجد شبكات مسجلة',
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
                        dataMode: AppDataGridDataMode.local,
                        allowSorting: true,
                        allowMultiColumnSorting: true,
                        allowTriStateSorting: true,
                        allowFiltering: true,
                        allowSelection: false,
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
                      pagination: AppDataGridPagination.cursorBased(
                        hasPrevious: data.previousCursor != null,
                        hasNext: data.nextCursor != null,
                        isLoading: data.isLoading,
                        onPrevious: callbacks.onPreviousPage,
                        onNext: callbacks.onNextPage,
                        pageLabel: 'تصفح سجل الشبكات',
                      ),
                      onCellTap:
                          data.isTrashView ? null : callbacks.onNetworkCellTap,
                      mobileItemBuilder: (context, network) =>
                          _NetworkMobileTile(
                            network: network,
                            onTap: data.isTrashView
                                ? () {}
                                : () => callbacks.onOpenNetwork(network),
                            actions: data.isTrashView
                                ? PlatformNetworkRowActionsMenu(
                                    onRestore: () async => data
                                        .gridSource
                                        .onRestoreRequested
                                        ?.call(network),
                                    canEdit: false,
                                    canDelete: false,
                                    canRestore: data.gridSource
                                        .onRestoreRequested != null,
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      PlatformNetworkStatusActionMenu(
                                        network: network,
                                        availableStatuses: data.gridSource
                                                    .onStatusRequested ==
                                                null
                                            ? const []
                                            : data.gridSource
                                                .availableTransitionsFor(network),
                                        onStatusChanged: (status, reason) => data
                                            .gridSource
                                            .onStatusRequested
                                            ?.call(network, status, reason),
                                      ),
                                      PlatformNetworkRowActionsMenu(
                                        onOpen: () =>
                                            callbacks.onOpenNetwork(network),
                                        onEdit: () async => data
                                            .gridSource
                                            .onEditRequested
                                            ?.call(network),
                                        onDelete: () async => data
                                            .gridSource
                                            .onDeleteRequested
                                            ?.call(network),
                                        canEdit: data.gridSource
                                            .onEditRequested != null,
                                        canDelete: data.gridSource
                                            .onDeleteRequested != null,
                                        canRestore: false,
                                      ),
                                    ],
                                  ),
                          ),
                    ),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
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
                            'النقر على أي صف يفتح ملف الشبكة؛ وتبقى إجراءات الحالة والتعديل والحذف مرتبطة بصلاحياتك.',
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

class _NetworkDirectoryToolbar extends StatelessWidget {
  const _NetworkDirectoryToolbar({
    required this.data,
    required this.callbacks,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasFilters = data.searchInput.text.trim().isNotEmpty ||
        (!data.isTrashView && data.statusFilter != null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final isWide = availableWidth >= 860;

        final searchField = Container(
          height: 48,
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
                size: 19,
                color: colors.primary,
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ForuiTextFormField(
                  control: ForuiTextFieldControl.lifted(
                    value: data.searchInput,
                    onChange: (value) =>
                        callbacks.onSearchChanged(value.text),
                  ),
                  hint: data.isTrashView
                      ? 'ابحث في الشبكات المحذوفة…'
                      : 'اسم الشبكة أو المالك أو الهاتف أو البريد',
                ),
              ),
              if (data.searchInput.text.isNotEmpty)
                CustomButton.icon(
                  icon: Icons.close_rounded,
                  tooltip: 'مسح البحث',
                  size: AppButtonSize.small,
                  onPressed: () => callbacks.onSearchChanged(''),
                ),
            ],
          ),
        );

        final statusFilters = _NetworkStatusFilters(
          selected: data.statusFilter,
          onChanged: callbacks.onStatusChanged,
          scrollController: data.statusFilterScrollController,
        );

        final columnChooser =
            AppDataGridColumnChooser<PlatformNetworkDirectoryEntity>(
          columns: data.gridSource.columns
              .where((column) =>
                  column.name != 'network' && column.name != 'actions')
              .toList(growable: false),
          onVisibilityChanged: callbacks.onColumnVisibilityChanged,
        );

        final actions = Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            columnChooser,
            if (hasFilters)
              CustomButton.icon(
                icon: Icons.filter_alt_off_rounded,
                tooltip: 'مسح جميع الفلاتر',
                size: AppButtonSize.small,
                onPressed: callbacks.onClearFilters,
              ),
            CustomButton.icon(
              icon: Icons.refresh_rounded,
              tooltip: 'تحديث الدليل',
              size: AppButtonSize.small,
              onPressed: data.isLoading ? null : callbacks.onRefresh,
            ),
            if (data.canViewTrash)
              CustomButton.icon(
                icon: data.isTrashView
                    ? Icons.folder_open_rounded
                    : Icons.delete_sweep_outlined,
                tooltip: data.isTrashView
                    ? 'العودة إلى دليل الشبكات'
                    : 'فتح سلة المحذوفات',
                size: AppButtonSize.small,
                onPressed: data.isLoading
                    ? null
                    : data.isTrashView
                        ? callbacks.onExitTrash
                        : callbacks.onOpenTrash,
              ),
          ],
        );

        return Container(
          width: availableWidth,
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
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.10),
                      borderRadius: AppRadius.mdRadius,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.isTrashView
                              ? 'إدارة الشبكات المحذوفة'
                              : 'البحث والتحكم في سجل الشبكات',
                          style: AppTypography.labelLarge.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'البحث العام خادمي؛ فلاتر الأعمدة والفرز للصفحة المحمّلة',
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions,
                ],
              ),
              SizedBox(height: AppSpacing.md),
              if (!data.isTrashView && isWide)
                Row(
                  children: [
                    Expanded(flex: 5, child: searchField),
                    SizedBox(width: AppSpacing.md),
                    Expanded(flex: 8, child: statusFilters),
                  ],
                )
              else ...[
                searchField,
                if (!data.isTrashView) ...[
                  SizedBox(height: AppSpacing.sm),
                  statusFilters,
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _NetworkStatusFilters extends StatelessWidget {
  const _NetworkStatusFilters({
    required this.selected,
    required this.onChanged,
    required this.scrollController,
  });

  final String? selected;
  final ValueChanged<String?> onChanged;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final statuses = NetworkStatus.values
        .where((status) => status.isKnown)
        .toList(growable: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(0.0, 520.0).toDouble()
            : 520.0;

        return SizedBox(
          width: width,
          child: Container(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.fullRadius,
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.filter_alt_outlined,
                  size: 15,
                  color: colors.primary,
                ),
                SizedBox(width: AppSpacing.xs),
                Text(
                  'الحالة',
                  style: AppTypography.labelSmall.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Container(
                  width: 1,
                  height: 20,
                  color: colors.outlineVariant,
                ),
                SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Scrollbar(
                    controller: scrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    interactive: true,
                    thickness: 4,
                    radius: const Radius.circular(8),
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerSignal: (event) {
                        if (event is! PointerScrollEvent ||
                            !scrollController.hasClients) {
                          return;
                        }
                        final position = scrollController.position;
                        if (!position.hasContentDimensions ||
                            position.maxScrollExtent <=
                                position.minScrollExtent) {
                          return;
                        }
                        GestureBinding.instance.pointerSignalResolver.register(
                          event,
                          (_) {
                            final delta = event.scrollDelta.dy != 0
                                ? event.scrollDelta.dy
                                : event.scrollDelta.dx;
                            final target = (position.pixels + delta)
                                .clamp(
                                  position.minScrollExtent,
                                  position.maxScrollExtent,
                                )
                                .toDouble();
                            if (target != position.pixels) {
                              scrollController.jumpTo(target);
                            }
                          },
                        );
                      },
                      child: ScrollConfiguration(
                        behavior: const MaterialScrollBehavior().copyWith(
                          dragDevices: {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                            PointerDeviceKind.trackpad,
                          },
                        ),
                        child: SingleChildScrollView(
                          controller: scrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const ClampingScrollPhysics(),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _NetworkStatusChoice(
                                label: 'الكل',
                                isSelected: selected == null,
                                onSelected: () => onChanged(null),
                              ),
                              SizedBox(width: AppSpacing.xs),
                              ...statuses.map((status) {
                                final presentation =
                                    EnumPresentationRegistry.resolveNetworkStatus(
                                  status,
                                );
                                return Padding(
                                  padding: EdgeInsetsDirectional.only(
                                    end: AppSpacing.xs,
                                  ),
                                  child: _NetworkStatusChoice(
                                    label: presentation.label,
                                    icon: presentation.icon,
                                    isSelected: selected == status.wireValue,
                                    onSelected: () =>
                                        onChanged(status.wireValue),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NetworkStatusChoice extends StatelessWidget {
  const _NetworkStatusChoice({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ChoiceChip(
      selected: isSelected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xs,
        0,
        AppSpacing.xs,
        0,
      ),
      labelPadding: EdgeInsetsDirectional.fromSTEB(
        icon == null ? 2 : 0,
        0,
        2,
        0,
      ),
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 13,
              color: isSelected
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            ),
      label: Text(label),
      labelStyle: AppTypography.labelSmall.copyWith(
        color: isSelected ? colors.onPrimaryContainer : colors.onSurface,
        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
      ),
      selectedColor: colors.primaryContainer,
      backgroundColor: colors.surfaceContainerLowest,
      side: BorderSide(
        color: isSelected
            ? colors.primary.withValues(alpha: 0.45)
            : colors.outlineVariant.withValues(alpha: 0.7),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.fullRadius,
      ),
    );
  }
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
