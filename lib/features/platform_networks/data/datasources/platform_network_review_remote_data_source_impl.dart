import 'package:netsales_dashboard/core/constants/api_constants.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/api_service.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_review_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_review_model.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

class PlatformNetworkReviewRemoteDataSourceImpl
    implements PlatformNetworkReviewRemoteDataSource {
  const PlatformNetworkReviewRemoteDataSourceImpl();

  @override
  Future<PlatformNetworkReviewPageEntity> getPendingNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) async {
    final response = await ApiService.instance
        .getList<PlatformNetworkReviewModel>(
          ApiConstants.networks,
          queryParameters: {
            'status': 'PENDING',
            if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
            if (columnFilters.isNotEmpty)
              'column_filters': [for (final filter in columnFilters) filter.toQueryMap()],
            if (sorts.isNotEmpty)
              'sorts': [for (final sort in sorts) sort.toQueryMap()],
          },
          cursor: cursor,
          perPage: 25,
          fromJson: PlatformNetworkReviewModel.fromJson,
        );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل طلبات اعتماد الشبكات.',
      );
    }

    return PlatformNetworkReviewPageEntity(
      items: response.data!,
      nextCursor: response.nextCursor,
      previousCursor: response.prevCursor,
    );
  }

  @override
  Future<PlatformNetworkReviewEntity> getNetwork(int networkId) async {
    final response = await ApiService.instance.get<PlatformNetworkReviewModel>(
      ApiConstants.network(networkId),
      fromJson: PlatformNetworkReviewModel.fromJson,
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل ملف الشبكة.',
      );
    }

    return response.data!;
  }

  @override
  Future<OperationResult<PlatformNetworkReviewEntity>> approveNetwork(int networkId) async {
    final response = await ApiService.instance.post<PlatformNetworkReviewModel>(
      ApiConstants.networkApprove(networkId),
      fromJson: PlatformNetworkReviewModel.fromJson,
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر اعتماد طلب الشبكة.',
      );
    }

    return OperationResult<PlatformNetworkReviewEntity>(
      data: response.data!,
      message: response.message,
    );
  }

  @override
  Future<OperationResult<PlatformNetworkReviewEntity>> rejectNetwork({
    required int networkId,
    required String reason,
  }) async {
    final response = await ApiService.instance.post<PlatformNetworkReviewModel>(
      ApiConstants.networkReject(networkId),
      data: {'rejection_reason': reason},
      fromJson: PlatformNetworkReviewModel.fromJson,
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر رفض طلب الشبكة.',
      );
    }

    return OperationResult<PlatformNetworkReviewEntity>(
      data: response.data!,
      message: response.message,
    );
  }
}
