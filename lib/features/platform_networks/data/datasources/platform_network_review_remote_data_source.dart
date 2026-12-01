import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

abstract interface class PlatformNetworkReviewRemoteDataSource {
  Future<PlatformNetworkReviewPageEntity> getPendingNetworks({
    String? cursor,
    String? search,
  });

  Future<PlatformNetworkReviewEntity> getNetwork(int networkId);

  Future<PlatformNetworkReviewEntity> approveNetwork(int networkId);

  Future<PlatformNetworkReviewEntity> rejectNetwork({
    required int networkId,
    required String reason,
  });
}
