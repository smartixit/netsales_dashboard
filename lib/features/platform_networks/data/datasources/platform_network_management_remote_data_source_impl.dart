import 'package:netsales_dashboard/core/constants/api_constants.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/api_service.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_management_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_directory_model.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_member_model.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

class PlatformNetworkManagementRemoteDataSourceImpl
    implements PlatformNetworkManagementRemoteDataSource {
  const PlatformNetworkManagementRemoteDataSourceImpl();

  @override
  Future<PlatformNetworkDirectoryPageEntity> getTrashedNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) async {
    final response = await ApiService.instance
        .getList<PlatformNetworkDirectoryModel>(
          ApiConstants.networksTrashed,
          cursor: cursor,
          perPage: 25,
          queryParameters: {
            if (search != null && search.trim().isNotEmpty)
              'search': search.trim(),
            if (columnFilters.isNotEmpty)
              'column_filters': [for (final filter in columnFilters) filter.toQueryMap()],
            if (sorts.isNotEmpty)
              'sorts': [for (final sort in sorts) sort.toQueryMap()],
          },
          fromJson: PlatformNetworkDirectoryModel.fromJson,
        );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل سلة الشبكات المحذوفة.',
      );
    }
    return PlatformNetworkDirectoryPageEntity(
      items: response.data!,
      nextCursor: response.nextCursor,
      previousCursor: response.prevCursor,
    );
  }

  @override
  Future<OperationResult<void>> bulkSetNetworkStatus({
    required List<int> networkIds,
    required String status,
    required String reason,
  }) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.platformNetworksBatchStatus,
      data: {'ids': networkIds, 'status': status, 'reason': reason},
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تطبيق الحالة على الشبكات المحددة.',
      );
    }
    return OperationResult(message: response.message);
  }

  @override
  Future<OperationResult<void>> bulkDeleteNetworks(List<int> networkIds) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.platformNetworksBatchDelete,
      data: {'ids': networkIds},
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر حذف الشبكات المحددة.',
      );
    }
    return OperationResult(message: response.message);
  }

  @override
  Future<OperationResult<void>> bulkRestoreNetworks(List<int> networkIds) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.platformNetworksBatchRestore,
      data: {'ids': networkIds},
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذرت استعادة الشبكات المحددة.',
      );
    }
    return OperationResult(message: response.message);
  }

  @override
  Future<PlatformNetworkMembersPageEntity> getMembers({
    required int networkId,
    String? cursor,
    String? search,
    String? status,
  }) async {
    final response = await ApiService.instance
        .getList<PlatformNetworkMemberModel>(
          ApiConstants.platformNetworkMembers(networkId),
          cursor: cursor,
          perPage: 25,
          queryParameters: {
            if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
            if (status != null && status.isNotEmpty) 'status': status,
          },
          fromJson: PlatformNetworkMemberModel.fromJson,
        );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل أعضاء الشبكة.',
      );
    }
    final summary = response.meta?['summary'];
    final summaryMap = JsonParser.map(summary);
    return PlatformNetworkMembersPageEntity(
      items: response.data!,
      nextCursor: response.nextCursor,
      previousCursor: response.prevCursor,
      total: JsonParser.intValue(summaryMap['total']),
      active: JsonParser.intValue(summaryMap['active']),
      suspended: JsonParser.intValue(summaryMap['suspended']),
      invited: JsonParser.intValue(summaryMap['invited']),
    );
  }

  @override
  Future<List<PlatformNetworkAssignableRoleEntity>> getAssignableRoles(
    int networkId,
  ) async {
    final response = await ApiService.instance
        .getList<PlatformNetworkAssignableRoleModel>(
          ApiConstants.platformNetworkMemberRoles(networkId),
          perPage: 25,
          fromJson: PlatformNetworkAssignableRoleModel.fromJson,
        );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل الأدوار القابلة للإسناد.',
      );
    }
    return response.data!;
  }

  @override
  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetwork({
    required int networkId,
    required Map<String, dynamic> fields,
  }) async {
    final response = await ApiService.instance.put<PlatformNetworkDirectoryModel>(
      ApiConstants.platformNetwork(networkId),
      data: fields,
      fromJson: PlatformNetworkDirectoryModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحديث بيانات الشبكة.',
      );
    }
    return OperationResult(
      data: response.data!,
      message: response.message,
    );
  }

  @override
  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetworkStatus({
    required int networkId,
    required String status,
    required String reason,
  }) async {
    final response = await ApiService.instance.post<PlatformNetworkDirectoryModel>(
      ApiConstants.platformNetworkStatus(networkId),
      data: {'status': status, 'reason': reason},
      fromJson: PlatformNetworkDirectoryModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تغيير حالة الشبكة.',
      );
    }
    return OperationResult(
      data: response.data!,
      message: response.message,
    );
  }

  @override
  Future<OperationResult<void>> deleteNetwork(int networkId) async {
    final response = await ApiService.instance.delete<dynamic>(
      ApiConstants.platformNetwork(networkId),
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر نقل الشبكة إلى سلة المحذوفات.',
      );
    }
    return OperationResult(message: response.message);
  }

  @override
  Future<OperationResult<void>> restoreNetwork(int networkId) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.platformNetworkRestore(networkId),
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر استعادة الشبكة.',
      );
    }
    return OperationResult(message: response.message);
  }

  @override
  Future<OperationResult<PlatformNetworkMemberEntity>> addMember({
    required int networkId,
    required String phoneNumber,
    required int roleId,
    required String status,
  }) async {
    final response = await ApiService.instance.post<PlatformNetworkMemberModel>(
      ApiConstants.platformNetworkMembers(networkId),
      data: {
        'user_phone_number': phoneNumber,
        'role_id': roleId,
        'status': status,
      },
      fromJson: PlatformNetworkMemberModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذرت إضافة العضوية.',
      );
    }
    return OperationResult(data: response.data!, message: response.message);
  }

  @override
  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberRole({
    required int networkId,
    required int userId,
    required int roleId,
    required String reason,
  }) async {
    final response = await ApiService.instance.put<PlatformNetworkMemberModel>(
      ApiConstants.platformNetworkMemberRole(networkId, userId),
      data: {'role_id': roleId, 'reason': reason},
      fromJson: PlatformNetworkMemberModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تغيير دور العضو.',
      );
    }
    return OperationResult(data: response.data!, message: response.message);
  }

  @override
  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberStatus({
    required int networkId,
    required int userId,
    required String status,
    required String reason,
  }) async {
    final response = await ApiService.instance.put<PlatformNetworkMemberModel>(
      ApiConstants.platformNetworkMemberStatus(networkId, userId),
      data: {'status': status, 'reason': reason},
      fromJson: PlatformNetworkMemberModel.fromJson,
    );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تغيير حالة العضوية.',
      );
    }
    return OperationResult(data: response.data!, message: response.message);
  }

  @override
  Future<OperationResult<void>> removeMember({
    required int networkId,
    required int userId,
    required String reason,
  }) async {
    final response = await ApiService.instance.delete<dynamic>(
      ApiConstants.platformNetworkMember(networkId, userId),
      data: {'reason': reason},
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر إنهاء عضوية المستخدم.',
      );
    }
    return OperationResult(message: response.message);
  }
}
