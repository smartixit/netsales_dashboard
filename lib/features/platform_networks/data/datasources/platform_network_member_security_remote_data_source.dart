import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';

abstract interface class PlatformNetworkMemberSecurityRemoteDataSource {
  Future<List<PlatformSecuritySessionEntity>> getSessions(int userId);
  Future<List<PlatformSecurityDeviceEntity>> getDevices(int userId);
  Future<List<PlatformSecurityBanEntity>> getUserBans(int userId);

  Future<OperationResult<void>> terminateSession(int sessionId);
  Future<OperationResult<void>> banUser({
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  });
  Future<OperationResult<void>> banDevice({
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  });
  Future<OperationResult<void>> unbanUser(int banId);
  Future<OperationResult<void>> unbanDevice(int banId);
}
