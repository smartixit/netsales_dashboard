import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_directory_repository.dart';
class GetPlatformNetworkRelationshipsUseCase {
  const GetPlatformNetworkRelationshipsUseCase(this.repository);
  final PlatformNetworkDirectoryRepository repository;
  Future<PlatformNetworkRelationshipsPageEntity> execute({required int networkId, String? cursor}) => repository.getRelationships(networkId: networkId, cursor: cursor);
}
