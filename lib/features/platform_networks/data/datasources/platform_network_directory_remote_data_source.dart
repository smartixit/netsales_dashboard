import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_agreement_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_event_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';

abstract interface class PlatformNetworkDirectoryRemoteDataSource {
  Future<PlatformNetworkDirectoryPageEntity> getNetworks({
    String? cursor,
    String? search,
    String? status,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  });
  Future<PlatformNetworkRelationshipsPageEntity> getRelationships({required int networkId, String? cursor});
  Future<PlatformNetworkAgreementsPageEntity> getAgreements({required int relationshipId, String? cursor});
  Future<PlatformNetworkEventsPageEntity> getEvents({required int relationshipId, String? cursor});
}
