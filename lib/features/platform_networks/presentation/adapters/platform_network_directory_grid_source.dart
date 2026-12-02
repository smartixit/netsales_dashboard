import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_column.dart';

class PlatformNetworkDirectoryGridSource
    extends NetSalesDataGridSource<PlatformNetworkDirectoryEntity> {
  PlatformNetworkDirectoryGridSource()
    : super(
        items: const <PlatformNetworkDirectoryEntity>[],
        columns: _columns,
      );

  static final List<AppDataGridColumn<PlatformNetworkDirectoryEntity>>
  _columns = [
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'network',
      label: 'الشبكة',
      valueGetter: (item) => item.name,
      width: 230,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'owner',
      label: 'المالك',
      valueGetter: (item) => item.holderName ?? '—',
      width: 170,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'phone',
      label: 'رقم التواصل',
      valueGetter: (item) => item.phoneNumber ?? '—',
      width: 150,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'location',
      label: 'الموقع',
      valueGetter: (item) =>
          item.locationLabel.isEmpty ? '—' : item.locationLabel,
      width: 210,
      allowSorting: false,
      allowFiltering: false,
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
      ),
      width: 145,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkDirectoryEntity>(
      name: 'created',
      label: 'تاريخ التسجيل',
      valueGetter: (item) => item.createdAt ?? '—',
      width: 165,
      allowSorting: false,
      allowFiltering: false,
    ),
  ];
}
