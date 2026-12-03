import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_directory_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_agreement_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_event_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_directory_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

class PlatformNetworkDirectoryRepositoryImpl implements PlatformNetworkDirectoryRepository {
  const PlatformNetworkDirectoryRepositoryImpl(this._remote);
  final PlatformNetworkDirectoryRemoteDataSource _remote;

  @override
  Future<PlatformNetworkDirectoryPageEntity> getNetworks({
    String? cursor,
    String? search,
    String? status,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) => _remote.getNetworks(
    cursor: cursor,
    search: search,
    status: status,
    columnFilters: columnFilters,
    sorts: sorts,
  );

  @override
  Future<PlatformNetworkRelationshipsPageEntity> getRelationships({required int networkId, String? cursor}) =>
      _remote.getRelationships(networkId: networkId, cursor: cursor);

  @override
  Future<PlatformNetworkAgreementsPageEntity> getAgreements({required int relationshipId, String? cursor}) =>
      _remote.getAgreements(relationshipId: relationshipId, cursor: cursor);

  @override
  Future<PlatformNetworkEventsPageEntity> getEvents({required int relationshipId, String? cursor}) =>
      _remote.getEvents(relationshipId: relationshipId, cursor: cursor);
}
