import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_review_repository.dart';

class GetPendingNetworksUseCase {
  const GetPendingNetworksUseCase(this._repository);

  final PlatformNetworkReviewRepository _repository;

  Future<PlatformNetworkReviewPageEntity> execute({
    String? cursor,
    String? search,
  }) {
    return _repository.getPendingNetworks(cursor: cursor, search: search);
  }
}
