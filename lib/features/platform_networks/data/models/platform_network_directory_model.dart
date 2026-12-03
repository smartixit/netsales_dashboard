import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';

class PlatformNetworkDirectoryModel extends PlatformNetworkDirectoryEntity {
  const PlatformNetworkDirectoryModel({
    required super.id,
    required super.name,
    required super.networkUuid,
    required super.status,
    required super.statusLabel,
    required super.holderName,
    required super.phoneNumber,
    required super.email,
    required super.address,
    required super.governorate,
    required super.directorate,
    required super.createdAt,
    required super.logoUrl,
    super.approvedAt,
    super.rejectedAt,
    super.rejectionReason,
  });

  factory PlatformNetworkDirectoryModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    final governorate = JsonParser.map(json['governorate']);
    final directorate = JsonParser.map(json['directorate']);

    return PlatformNetworkDirectoryModel(
      id: JsonParser.intValue(json['network_id']),
      name: JsonParser.string(json['network_name']),
      networkUuid: JsonParser.string(json['network_uuid']),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status_label']),
      holderName: JsonParser.nullableString(json['network_holder_name']),
      phoneNumber: JsonParser.nullableString(json['network_phone_number']),
      email: JsonParser.nullableString(json['network_email']),
      address: JsonParser.nullableString(json['network_address']),
      governorate: JsonParser.nullableString(governorate['governorate_name']),
      directorate: JsonParser.nullableString(directorate['directorate_name']),
      createdAt: JsonParser.nullableString(json['created_at']),
      logoUrl: JsonParser.nullableString(json['network_profile_logo']),
      approvedAt: JsonParser.nullableString(json['approved_at']),
      rejectedAt: JsonParser.nullableString(json['rejected_at']),
      rejectionReason: JsonParser.nullableString(json['rejection_reason']),
    );
  }
}
