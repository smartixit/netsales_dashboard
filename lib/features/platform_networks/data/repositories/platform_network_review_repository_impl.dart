import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_review_remote_data_source.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_review_repository.dart';

class PlatformNetworkReviewRepositoryImpl
    implements PlatformNetworkReviewRepository {
  const PlatformNetworkReviewRepositoryImpl(this._remoteDataSource);

  final PlatformNetworkReviewRemoteDataSource _remoteDataSource;

  @override
  Future<PlatformNetworkReviewPageEntity> getPendingNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) {
    return _remoteDataSource.getPendingNetworks(
      cursor: cursor,
      search: search,
      columnFilters: columnFilters,
      sorts: sorts,
    );
  }

  @override
  Future<PlatformNetworkReviewEntity> getNetwork(int networkId) {
    return _remoteDataSource.getNetwork(networkId);
  }

  @override
  Future<OperationResult<PlatformNetworkReviewEntity>> approveNetwork(int networkId) {
    return _remoteDataSource.approveNetwork(networkId);
  }

  @override
  Future<OperationResult<PlatformNetworkReviewEntity>> rejectNetwork({
    required int networkId,
    required String reason,
  }) {
    return _remoteDataSource.rejectNetwork(
      networkId: networkId,
      reason: reason,
    );
  }
}
