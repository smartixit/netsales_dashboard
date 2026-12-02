import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_agreement_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_directory_repository.dart';
class GetPlatformNetworkAgreementsUseCase {
  const GetPlatformNetworkAgreementsUseCase(this.repository);
  final PlatformNetworkDirectoryRepository repository;
  Future<PlatformNetworkAgreementsPageEntity> execute({required int relationshipId, String? cursor}) => repository.getAgreements(relationshipId: relationshipId, cursor: cursor);
}
