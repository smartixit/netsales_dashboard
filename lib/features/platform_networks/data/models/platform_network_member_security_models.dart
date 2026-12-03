import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';

class PlatformSecuritySessionModel extends PlatformSecuritySessionEntity {
  const PlatformSecuritySessionModel({
    required super.id,
    required super.status,
    required super.statusLabel,
    required super.isCurrent,
    required super.ipAddress,
    required super.userAgent,
    required super.deviceUuid,
    required super.loggedAt,
    required super.lastActivityAt,
    required super.expiresAt,
  });

  factory PlatformSecuritySessionModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    return PlatformSecuritySessionModel(
      id: JsonParser.intValue(json['session_id']),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status_label']),
      isCurrent: JsonParser.boolean(json['is_current']),
      ipAddress: JsonParser.nullableString(json['ip_address']),
      userAgent: JsonParser.nullableString(json['user_agent']),
      deviceUuid: JsonParser.nullableString(json['device_uuid']),
      loggedAt: JsonParser.nullableString(json['logged_at']),
      lastActivityAt: JsonParser.nullableString(json['last_activity_at']),
      expiresAt: JsonParser.nullableString(json['expires_at']),
    );
  }
}

class PlatformSecurityBanModel extends PlatformSecurityBanEntity {
  const PlatformSecurityBanModel({
    required super.id,
    required super.userId,
    required super.deviceId,
    required super.banType,
    required super.banTypeLabel,
    required super.reason,
    required super.startAt,
    required super.endAt,
    required super.isActive,
    required super.bannedByName,
  });

  factory PlatformSecurityBanModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    final bannedBy = JsonParser.map(json['banned_by_user']);
    return PlatformSecurityBanModel(
      id: JsonParser.intValue(json['ban_id']),
      userId: JsonParser.nullableInt(json['user_id']),
      deviceId: JsonParser.nullableInt(json['device_id']),
      banType: JsonParser.string(json['ban_type']),
      banTypeLabel: JsonParser.string(json['ban_type_label']),
      reason: JsonParser.nullableString(json['ban_reason']),
      startAt: JsonParser.nullableString(json['start_at']),
      endAt: JsonParser.nullableString(json['end_at']),
      isActive: JsonParser.boolean(json['is_active']),
      bannedByName: JsonParser.nullableString(bannedBy['user_full_name']),
    );
  }
}

class PlatformSecurityDeviceModel extends PlatformSecurityDeviceEntity {
  const PlatformSecurityDeviceModel({
    required super.id,
    required super.uuid,
    required super.name,
    required super.type,
    required super.typeLabel,
    required super.status,
    required super.statusLabel,
    required super.isPrimary,
    required super.lastUsedAt,
    required super.bans,
  });

  factory PlatformSecurityDeviceModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    return PlatformSecurityDeviceModel(
      id: JsonParser.intValue(json['device_id']),
      uuid: JsonParser.string(json['device_uuid']),
      name: JsonParser.string(json['device_name'], 'جهاز غير معروف'),
      type: JsonParser.string(json['device_type']),
      typeLabel: JsonParser.string(json['device_type_label']),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status_label']),
      isPrimary: JsonParser.boolean(json['is_primary']),
      lastUsedAt: JsonParser.nullableString(json['last_used_at']),
      bans: JsonParser.listOf(
        json['security_bans'],
        PlatformSecurityBanModel.fromJson,
      ),
    );
  }
}
