class PlatformNetworkMemberSecurityProfileEntity {
  const PlatformNetworkMemberSecurityProfileEntity({
    required this.sessions,
    required this.devices,
    required this.userBans,
  });

  final List<PlatformSecuritySessionEntity> sessions;
  final List<PlatformSecurityDeviceEntity> devices;
  final List<PlatformSecurityBanEntity> userBans;
}

class PlatformSecuritySessionEntity {
  const PlatformSecuritySessionEntity({
    required this.id,
    required this.status,
    required this.statusLabel,
    required this.isCurrent,
    required this.ipAddress,
    required this.userAgent,
    required this.deviceUuid,
    required this.loggedAt,
    required this.lastActivityAt,
    required this.expiresAt,
  });

  final int id;
  final String status;
  final String statusLabel;
  final bool isCurrent;
  final String? ipAddress;
  final String? userAgent;
  final String? deviceUuid;
  final String? loggedAt;
  final String? lastActivityAt;
  final String? expiresAt;
}

class PlatformSecurityDeviceEntity {
  const PlatformSecurityDeviceEntity({
    required this.id,
    required this.uuid,
    required this.name,
    required this.type,
    required this.typeLabel,
    required this.status,
    required this.statusLabel,
    required this.isPrimary,
    required this.lastUsedAt,
    required this.bans,
  });

  final int id;
  final String uuid;
  final String name;
  final String type;
  final String typeLabel;
  final String status;
  final String statusLabel;
  final bool isPrimary;
  final String? lastUsedAt;
  final List<PlatformSecurityBanEntity> bans;
}

class PlatformSecurityBanEntity {
  const PlatformSecurityBanEntity({
    required this.id,
    required this.userId,
    required this.deviceId,
    required this.banType,
    required this.banTypeLabel,
    required this.reason,
    required this.startAt,
    required this.endAt,
    required this.isActive,
    required this.bannedByName,
  });

  final int id;
  final int? userId;
  final int? deviceId;
  final String banType;
  final String banTypeLabel;
  final String? reason;
  final String? startAt;
  final String? endAt;
  final bool isActive;
  final String? bannedByName;
}
