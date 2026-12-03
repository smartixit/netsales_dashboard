import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_directory_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
class GetPlatformNetworkDirectoryUseCase {
  const GetPlatformNetworkDirectoryUseCase(this.repository);
  final PlatformNetworkDirectoryRepository repository;
  Future<PlatformNetworkDirectoryPageEntity> execute({
    String? cursor,
    String? search,
    String? status,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) => repository.getNetworks(
    cursor: cursor,
    search: search,
    status: status,
    columnFilters: columnFilters,
    sorts: sorts,
  );
}
