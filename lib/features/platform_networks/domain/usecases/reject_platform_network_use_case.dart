import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_review_repository.dart';

class RejectPlatformNetworkUseCase {
  const RejectPlatformNetworkUseCase(this._repository);

  final PlatformNetworkReviewRepository _repository;

  Future<OperationResult<PlatformNetworkReviewEntity>> execute({
    required int networkId,
    required String reason,
  }) {
    return _repository.rejectNetwork(networkId: networkId, reason: reason);
  }
}
