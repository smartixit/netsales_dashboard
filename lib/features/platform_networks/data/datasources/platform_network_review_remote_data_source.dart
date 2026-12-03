import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

abstract interface class PlatformNetworkReviewRemoteDataSource {
  Future<PlatformNetworkReviewPageEntity> getPendingNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  });

  Future<PlatformNetworkReviewEntity> getNetwork(int networkId);

  Future<OperationResult<PlatformNetworkReviewEntity>> approveNetwork(int networkId);

  Future<OperationResult<PlatformNetworkReviewEntity>> rejectNetwork({
    required int networkId,
    required String reason,
  });
}
