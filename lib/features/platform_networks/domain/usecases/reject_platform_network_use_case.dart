import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_review_repository.dart';

class RejectPlatformNetworkUseCase {
  const RejectPlatformNetworkUseCase(this._repository);

  final PlatformNetworkReviewRepository _repository;

  Future<PlatformNetworkReviewEntity> execute({
    required int networkId,
    required String reason,
  }) {
    return _repository.rejectNetwork(networkId: networkId, reason: reason);
  }
}
