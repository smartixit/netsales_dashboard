import 'package:netsales_dashboard/core/constants/api_constants.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/api_service.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_directory_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_agreement_model.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_event_model.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_relationship_model.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_directory_model.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_agreement_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_event_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

class PlatformNetworkDirectoryRemoteDataSourceImpl implements PlatformNetworkDirectoryRemoteDataSource {
  const PlatformNetworkDirectoryRemoteDataSourceImpl();

  @override
  Future<PlatformNetworkDirectoryPageEntity> getNetworks({
    String? cursor,
    String? search,
    String? status,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) async {
    final response = await ApiService.instance.getList<PlatformNetworkDirectoryModel>(
      ApiConstants.networks,
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (status != null && status.isNotEmpty) 'status': status,
        if (columnFilters.isNotEmpty)
          'column_filters': [for (final filter in columnFilters) filter.toQueryMap()],
        if (sorts.isNotEmpty)
          'sorts': [for (final sort in sorts) sort.toQueryMap()],
      },
      cursor: cursor,
      perPage: 25,
      fromJson: PlatformNetworkDirectoryModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(response.message.isNotEmpty ? response.message : 'تعذر تحميل دليل الشبكات.');
    }
    return PlatformNetworkDirectoryPageEntity(
      items: response.data!,
      nextCursor: response.nextCursor,
      previousCursor: response.prevCursor,
    );
  }

  @override
  Future<PlatformNetworkRelationshipsPageEntity> getRelationships({required int networkId, String? cursor}) async {
    final response = await ApiService.instance.getList<PlatformNetworkRelationshipModel>(
      ApiConstants.networkPosList(networkId),
      cursor: cursor,
      perPage: 20,
      fromJson: PlatformNetworkRelationshipModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(response.message.isNotEmpty ? response.message : 'تعذر تحميل نقاط البيع المرتبطة بالشبكة.');
    }
    return PlatformNetworkRelationshipsPageEntity(items: response.data!, nextCursor: response.nextCursor, previousCursor: response.prevCursor);
  }

  @override
  Future<PlatformNetworkAgreementsPageEntity> getAgreements({required int relationshipId, String? cursor}) async {
    final response = await ApiService.instance.getList<PlatformNetworkAgreementModel>(
      ApiConstants.networkPosAgreements(relationshipId),
      cursor: cursor,
      perPage: 15,
      fromJson: PlatformNetworkAgreementModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(response.message.isNotEmpty ? response.message : 'تعذر تحميل اتفاقيات العلاقة.');
    }
    return PlatformNetworkAgreementsPageEntity(items: response.data!, nextCursor: response.nextCursor, previousCursor: response.prevCursor);
  }

  @override
  Future<PlatformNetworkEventsPageEntity> getEvents({required int relationshipId, String? cursor}) async {
    final response = await ApiService.instance.getList<PlatformNetworkEventModel>(
      ApiConstants.networkPosEvents(relationshipId),
      cursor: cursor,
      perPage: 20,
      fromJson: PlatformNetworkEventModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(response.message.isNotEmpty ? response.message : 'تعذر تحميل سجل أحداث العلاقة.');
    }
    return PlatformNetworkEventsPageEntity(items: response.data!, nextCursor: response.nextCursor, previousCursor: response.prevCursor);
  }
}
