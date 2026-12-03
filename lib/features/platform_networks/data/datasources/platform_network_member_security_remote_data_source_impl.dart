import 'package:netsales_dashboard/core/constants/api_constants.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/api_service.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_member_security_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_member_security_models.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';

class PlatformNetworkMemberSecurityRemoteDataSourceImpl
    implements PlatformNetworkMemberSecurityRemoteDataSource {
  const PlatformNetworkMemberSecurityRemoteDataSourceImpl();

  @override
  Future<List<PlatformSecuritySessionEntity>> getSessions(int userId) async {
    final response = await ApiService.instance
        .getList<PlatformSecuritySessionModel>(
          ApiConstants.securityUserSessions(userId),
          perPage: 100,
          fromJson: PlatformSecuritySessionModel.fromJson,
        );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل جلسات المستخدم.',
      );
    }
    return response.data ?? const [];
  }

  @override
  Future<List<PlatformSecurityDeviceEntity>> getDevices(int userId) async {
    final response = await ApiService.instance
        .getList<PlatformSecurityDeviceModel>(
          ApiConstants.securityUserDevices(userId),
          perPage: 100,
          fromJson: PlatformSecurityDeviceModel.fromJson,
        );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل أجهزة المستخدم.',
      );
    }
    return response.data ?? const [];
  }

  @override
  Future<List<PlatformSecurityBanEntity>> getUserBans(int userId) async {
    final response = await ApiService.instance
        .getList<PlatformSecurityBanModel>(
          ApiConstants.securityUserBans(userId),
          perPage: 100,
          fromJson: PlatformSecurityBanModel.fromJson,
        );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل سجل حظر المستخدم.',
      );
    }
    return response.data ?? const [];
  }

  @override
  Future<OperationResult<void>> terminateSession(int sessionId) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.securityTerminateSession(sessionId),
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر إنهاء جلسة المستخدم.',
    );
  }

  @override
  Future<OperationResult<void>> banUser({
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.securityBanUser,
      data: {
        'user_id': userId,
        'ban_type': banType,
        'ban_reason': reason,
        if (banType == 'TEMPORARY' && endAt != null) 'end_at': endAt,
      },
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر تطبيق الحظر الأمني على المستخدم.',
    );
  }

  @override
  Future<OperationResult<void>> banDevice({
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.securityBanDevice,
      data: {
        'device_id': deviceId,
        'ban_type': banType,
        'ban_reason': reason,
        if (banType == 'TEMPORARY' && endAt != null) 'end_at': endAt,
      },
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر تطبيق الحظر الأمني على الجهاز.',
    );
  }

  @override
  Future<OperationResult<void>> unbanUser(int banId) async {
    final response = await ApiService.instance.delete<dynamic>(
      ApiConstants.securityUnbanUser(banId),
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر رفع الحظر عن المستخدم.',
    );
  }

  @override
  Future<OperationResult<void>> unbanDevice(int banId) async {
    final response = await ApiService.instance.delete<dynamic>(
      ApiConstants.securityUnbanDevice(banId),
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر رفع الحظر عن الجهاز.',
    );
  }

  OperationResult<void> _operationResult(
    bool success,
    String message,
    String fallback,
  ) {
    if (!success) {
      throw AppException(message.isNotEmpty ? message : fallback);
    }
    return OperationResult(message: message.isNotEmpty ? message : fallback);
  }
}
