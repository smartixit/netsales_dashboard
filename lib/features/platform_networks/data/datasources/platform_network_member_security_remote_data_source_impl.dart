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
  Future<List<PlatformSecuritySessionEntity>> getSessions(
    int networkId,
    int userId,
  ) async {
    final response = await ApiService.instance
        .getList<PlatformSecuritySessionModel>(
          ApiConstants.platformNetworkMemberSecuritySessions(networkId, userId),
          perPage: 100,
          fromJson: PlatformSecuritySessionModel.fromJson,
        );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل جلسات عضو الشبكة.',
      );
    }
    return response.data ?? const [];
  }

  @override
  Future<List<PlatformSecurityDeviceEntity>> getDevices(
    int networkId,
    int userId,
  ) async {
    final response = await ApiService.instance
        .getList<PlatformSecurityDeviceModel>(
          ApiConstants.platformNetworkMemberSecurityDevices(networkId, userId),
          perPage: 100,
          fromJson: PlatformSecurityDeviceModel.fromJson,
        );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل أجهزة عضو الشبكة.',
      );
    }
    return response.data ?? const [];
  }

  @override
  Future<List<PlatformSecurityBanEntity>> getUserBans(
    int networkId,
    int userId,
  ) async {
    final response = await ApiService.instance
        .getList<PlatformSecurityBanModel>(
          ApiConstants.platformNetworkMemberSecurityBans(networkId, userId),
          perPage: 100,
          fromJson: PlatformSecurityBanModel.fromJson,
        );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل سجل الحظر الأمني لعضو الشبكة.',
      );
    }
    return response.data ?? const [];
  }

  @override
  Future<OperationResult<void>> terminateSession({
    required int networkId,
    required int userId,
    required int sessionId,
  }) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.platformNetworkMemberSecuritySessionTermination(
        networkId,
        userId,
        sessionId,
      ),
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر إنهاء جلسة عضو الشبكة.',
    );
  }

  @override
  Future<OperationResult<void>> banUser({
    required int networkId,
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.platformNetworkMemberSecurityBan(networkId, userId),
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
      'تعذر تطبيق الحظر الأمني على عضو الشبكة.',
    );
  }

  @override
  Future<OperationResult<void>> banDevice({
    required int networkId,
    required int userId,
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.platformNetworkMemberSecurityDeviceBan(
        networkId,
        userId,
        deviceId,
      ),
      data: {
        'user_id': userId,
        'device_id': deviceId,
        'ban_type': banType,
        'ban_reason': reason,
        if (banType == 'TEMPORARY' && endAt != null) 'end_at': endAt,
      },
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر تطبيق الحظر الأمني على جهاز عضو الشبكة.',
    );
  }

  @override
  Future<OperationResult<void>> unbanUser({
    required int networkId,
    required int userId,
    required int banId,
  }) async {
    final response = await ApiService.instance.delete<dynamic>(
      ApiConstants.platformNetworkMemberSecurityUserUnban(
        networkId,
        userId,
        banId,
      ),
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر رفع الحظر عن عضو الشبكة.',
    );
  }

  @override
  Future<OperationResult<void>> unbanDevice({
    required int networkId,
    required int userId,
    required int banId,
  }) async {
    final response = await ApiService.instance.delete<dynamic>(
      ApiConstants.platformNetworkMemberSecurityDeviceUnban(
        networkId,
        userId,
        banId,
      ),
    );
    return _operationResult(
      response.success,
      response.message,
      'تعذر رفع الحظر عن جهاز عضو الشبكة.',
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
