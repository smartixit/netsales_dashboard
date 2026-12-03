class PlatformNetworkMemberEntity {
  const PlatformNetworkMemberEntity({
    required this.id,
    required this.networkId,
    required this.userId,
    required this.roleId,
    required this.status,
    required this.statusLabel,
    required this.isOwner,
    required this.userName,
    required this.phoneNumber,
    required this.email,
    required this.userStatus,
    this.userProfileLogo,
    required this.roleName,
    required this.roleKey,
    required this.createdAt,
  });

  final int id;
  final int networkId;
  final int userId;
  final int roleId;
  final String status;
  final String statusLabel;
  final bool isOwner;
  final String userName;
  final String phoneNumber;
  final String? email;
  final String userStatus;
  final String? userProfileLogo;
  final String roleName;
  final String roleKey;
  final String? createdAt;
}

class PlatformNetworkAssignableRoleEntity {
  const PlatformNetworkAssignableRoleEntity({
    required this.id,
    required this.key,
    required this.name,
  });

  final int id;
  final String key;
  final String name;
}

class PlatformNetworkMembersPageEntity {
  const PlatformNetworkMembersPageEntity({
    required this.items,
    required this.nextCursor,
    required this.previousCursor,
    required this.total,
    required this.active,
    required this.suspended,
    required this.invited,
  });

  final List<PlatformNetworkMemberEntity> items;
  final String? nextCursor;
  final String? previousCursor;
  final int total;
  final int active;
  final int suspended;
  final int invited;
}
