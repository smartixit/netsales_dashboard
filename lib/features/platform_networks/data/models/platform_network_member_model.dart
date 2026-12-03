import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';

class PlatformNetworkMemberModel extends PlatformNetworkMemberEntity {
  const PlatformNetworkMemberModel({
    required super.id,
    required super.networkId,
    required super.userId,
    required super.roleId,
    required super.status,
    required super.statusLabel,
    required super.isOwner,
    required super.userName,
    required super.phoneNumber,
    required super.email,
    required super.userStatus,
    super.userProfileLogo,
    required super.roleName,
    required super.roleKey,
    required super.createdAt,
  });

  factory PlatformNetworkMemberModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    final user = JsonParser.map(json['user']);
    final role = JsonParser.map(json['role']);
    return PlatformNetworkMemberModel(
      id: JsonParser.intValue(json['id']),
      networkId: JsonParser.intValue(json['network_id']),
      userId: JsonParser.intValue(json['user_id']),
      roleId: JsonParser.intValue(json['role_id']),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status_label']),
      isOwner: json['is_owner'] == true,
      userName: JsonParser.nullableString(user['user_full_name']) ?? 'مستخدم',
      phoneNumber: JsonParser.string(user['user_phone_number']),
      email: JsonParser.nullableString(user['user_email']),
      userStatus: JsonParser.string(user['status']),
      userProfileLogo: JsonParser.nullableString(user['user_profile_logo']),
      roleName: JsonParser.nullableString(role['role_name']) ?? 'دور غير معروف',
      roleKey: JsonParser.string(role['role_key']),
      createdAt: JsonParser.nullableString(json['created_at']),
    );
  }
}

class PlatformNetworkAssignableRoleModel
    extends PlatformNetworkAssignableRoleEntity {
  const PlatformNetworkAssignableRoleModel({
    required super.id,
    required super.key,
    required super.name,
  });

  factory PlatformNetworkAssignableRoleModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    return PlatformNetworkAssignableRoleModel(
      id: JsonParser.intValue(json['role_id']),
      key: JsonParser.string(json['role_key']),
      name: JsonParser.string(json['role_name']),
    );
  }
}
