import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_action_menus.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_column.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';

class PlatformNetworkDirectoryGridSource
    extends NetSalesDataGridSource<PlatformNetworkDirectoryEntity> {
  PlatformNetworkDirectoryGridSource()
    : super(
        items: const <PlatformNetworkDirectoryEntity>[],
        columns: _baseColumns,
      ) {
    updateColumns(_buildColumns());
  }

  void Function(PlatformNetworkDirectoryEntity, NetworkStatus, String)?
      onStatusRequested;
  void Function(PlatformNetworkDirectoryEntity)? onOpenRequested;
  void Function(PlatformNetworkDirectoryEntity)? onEditRequested;
  void Function(PlatformNetworkDirectoryEntity)? onDeleteRequested;
  void Function(PlatformNetworkDirectoryEntity)? onRestoreRequested;
  bool isTrashView = false;

  void configureActions({
    required void Function(PlatformNetworkDirectoryEntity)? onOpen,
    required void Function(PlatformNetworkDirectoryEntity, NetworkStatus, String)?
        onStatus,
    required void Function(PlatformNetworkDirectoryEntity)? onEdit,
    required void Function(PlatformNetworkDirectoryEntity)? onDelete,
    required void Function(PlatformNetworkDirectoryEntity)? onRestore,
    required bool trashView,
  }) {
    final actionVisibilityChanged =
        (onOpenRequested == null) != (onOpen == null) ||
        (onStatusRequested == null) != (onStatus == null) ||
        (onEditRequested == null) != (onEdit == null) ||
        (onDeleteRequested == null) != (onDelete == null) ||
        (onRestoreRequested == null) != (onRestore == null) ||
        isTrashView != trashView;

    onOpenRequested = onOpen;
    onStatusRequested = onStatus;
    onEditRequested = onEdit;
    onDeleteRequested = onDelete;
    onRestoreRequested = onRestore;
    isTrashView = trashView;

    // Permissions and trash mode can be hydrated after the grid has built its
    // row widgets. Refresh those rows when the visible actions actually change.
    if (actionVisibilityChanged) notifyDataSourceListeners();
  }

  List<NetworkStatus> availableTransitionsFor(
    PlatformNetworkDirectoryEntity network,
  ) => switch (NetworkStatus.fromWire(network.status)) {
    NetworkStatus.active => const [
      NetworkStatus.inactive,
      NetworkStatus.banned,
    ],
    NetworkStatus.inactive => const [
      NetworkStatus.active,
      NetworkStatus.banned,
    ],
    NetworkStatus.banned => const [NetworkStatus.inactive],
    NetworkStatus.pending ||
    NetworkStatus.rejected ||
    NetworkStatus.unknown => const [],
  };

  static final List<AppDataGridColumn<PlatformNetworkDirectoryEntity>>
  _baseColumns = [
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'network',
      label: 'الشبكة',
      valueGetter: (item) => item.name,
      cellBuilder: (context, item, value) => Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: CustomCachedImage.logo(
              url: item.logoUrl,
              size: 40,
              fallbackText: item.name.isEmpty ? 'N' : item.name.substring(0, 1),
              fallbackTextStyle: AppTypography.titleMedium.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.networkUuid.isEmpty
                      ? 'معرف الشبكة غير متاح'
                      : item.networkUuid,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      width: 260,
      allowSorting: true,
      allowFiltering: true,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'owner',
      label: 'المالك',
      valueGetter: (item) => item.holderName ?? '—',
      width: 170,
      allowSorting: true,
      allowFiltering: true,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'phone',
      label: 'رقم التواصل',
      valueGetter: (item) => item.phoneNumber ?? '—',
      width: 145,
      allowSorting: true,
      allowFiltering: true,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'location',
      label: 'النطاق الجغرافي',
      valueGetter: (item) =>
          item.locationLabel.isEmpty ? '—' : item.locationLabel,
      width: 220,
      allowSorting: true,
      allowFiltering: true,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'status',
      label: 'الحالة',
      valueGetter: (item) => item.statusLabel,
      cellBuilder: (context, item, value) => CustomStatusBadge.fromPresentation(
        EnumPresentationRegistry.resolveNetworkStatus(
          NetworkStatus.fromWire(item.status),
          serverLabel: item.statusLabel,
        ),
        isCompact: true,
        showDot: true,
      ),
      width: 140,
      allowSorting: true,
      allowFiltering: true,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'created',
      label: 'تاريخ التسجيل',
      valueGetter: (item) => item.createdAt ?? '—',
      width: 170,
      allowSorting: true,
      allowFiltering: true,
    ),
  ];

  AppDataGridColumn<PlatformNetworkDirectoryEntity>
  get _networkIdentityColumn => AppDataGridColumn<PlatformNetworkDirectoryEntity>(
    name: 'network',
    label: 'الشبكة',
    valueGetter: (item) => item.name,
    cellBuilder: (context, item, value) => Row(
      children: [
        Expanded(
          child: MouseRegion(
            cursor: onOpenRequested == null
                ? MouseCursor.defer
                : SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpenRequested == null
                  ? null
                  : () => onOpenRequested!.call(item),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: CustomCachedImage.logo(
                      url: item.logoUrl,
                      size: 40,
                      fallbackText:
                          item.name.isEmpty ? 'N' : item.name.substring(0, 1),
                      fallbackTextStyle: AppTypography.titleMedium.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall.copyWith(
                            color: context.colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.networkUuid.isEmpty
                              ? 'معرف الشبكة غير متاح'
                              : item.networkUuid,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (isTrashView)
          PlatformNetworkRowActionsMenu(
            onRestore: () async => onRestoreRequested?.call(item),
            canEdit: false,
            canDelete: false,
            canRestore: onRestoreRequested != null,
          )
        else
          PlatformNetworkRowActionsMenu(
            onOpen: onOpenRequested == null
                ? null
                : () => onOpenRequested!.call(item),
            onEdit: onEditRequested == null
                ? null
                : () async => onEditRequested!.call(item),
            onDelete: onDeleteRequested == null
                ? null
                : () async => onDeleteRequested!.call(item),
            canEdit: onEditRequested != null,
            canDelete: onDeleteRequested != null,
            canRestore: false,
          ),
      ],
    ),
    width: 300,
    allowSorting: true,
    allowFiltering: true,
  );

  AppDataGridColumn<PlatformNetworkDirectoryEntity> get _statusColumn =>
      AppDataGridColumn<PlatformNetworkDirectoryEntity>(
        name: 'status',
        label: 'الحالة',
        valueGetter: (item) => item.statusLabel,
        cellBuilder: (context, item, value) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomStatusBadge.fromPresentation(
              EnumPresentationRegistry.resolveNetworkStatus(
                NetworkStatus.fromWire(item.status),
                serverLabel: item.statusLabel,
              ),
              isCompact: true,
              showDot: true,
            ),
            const SizedBox(width: 8),
            PlatformNetworkStatusActionMenu(
              network: item,
              availableStatuses: onStatusRequested == null
                  ? const []
                  : availableTransitionsFor(item),
              onStatusChanged: (status, reason) =>
                  onStatusRequested?.call(item, status, reason),
              showStatusBadge: false,
            ),
          ],
        ),
        width: 205,
        allowSorting: true,
        allowFiltering: true,
      );

  List<AppDataGridColumn<PlatformNetworkDirectoryEntity>> _buildColumns() => [
    _networkIdentityColumn,
    ..._baseColumns
        .where((column) => column.name != 'network')
        .map((column) => column.name == 'status' ? _statusColumn : column),
  ];

}
