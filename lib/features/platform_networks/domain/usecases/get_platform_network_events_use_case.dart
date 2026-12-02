import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_event_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_directory_repository.dart';
class GetPlatformNetworkEventsUseCase {
  const GetPlatformNetworkEventsUseCase(this.repository);
  final PlatformNetworkDirectoryRepository repository;
  Future<PlatformNetworkEventsPageEntity> execute({required int relationshipId, String? cursor}) => repository.getEvents(relationshipId: relationshipId, cursor: cursor);
}
