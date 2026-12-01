import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_review_repository.dart';

class GetPlatformNetworkReviewUseCase {
  const GetPlatformNetworkReviewUseCase(this._repository);

  final PlatformNetworkReviewRepository _repository;

  Future<PlatformNetworkReviewEntity> execute(int networkId) {
    return _repository.getNetwork(networkId);
  }
}
