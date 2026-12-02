import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkReviewModel extends PlatformNetworkReviewEntity {
  const PlatformNetworkReviewModel({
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
    required super.approvedAt,
    required super.rejectedAt,
    required super.rejectionReason,
    required super.logoUrl,
  });

  factory PlatformNetworkReviewModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    final governorate = JsonParser.map(json['governorate']);
    final directorate = JsonParser.map(json['directorate']);

    return PlatformNetworkReviewModel(
      id: JsonParser.intValue(json['network_id']),
      name: JsonParser.string(json['network_name']),
      networkUuid: JsonParser.string(json['network_uuid']),
      status: NetworkStatus.fromWire(JsonParser.nullableString(json['status'])),
      statusLabel: JsonParser.string(json['status_label']),
      holderName: JsonParser.nullableString(json['network_holder_name']),
      phoneNumber: JsonParser.nullableString(json['network_phone_number']),
      email: JsonParser.nullableString(json['network_email']),
      address: JsonParser.nullableString(json['network_address']),
      governorate: JsonParser.nullableString(governorate['governorate_name']),
      directorate: JsonParser.nullableString(directorate['directorate_name']),
      createdAt: JsonParser.nullableString(json['created_at']),
      approvedAt: JsonParser.nullableString(json['approved_at']),
      rejectedAt: JsonParser.nullableString(json['rejected_at']),
      rejectionReason: JsonParser.nullableString(json['rejection_reason']),
      logoUrl: JsonParser.nullableString(json['network_profile_logo']),
    );
  }
}
