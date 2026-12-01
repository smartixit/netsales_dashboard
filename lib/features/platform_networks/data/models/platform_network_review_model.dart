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
    final json = value is Map<String, dynamic>
        ? value
        : value is Map
            ? Map<String, dynamic>.from(value)
            : const <String, dynamic>{};
    final governorate = _asMap(json['governorate']);
    final directorate = _asMap(json['directorate']);

    return PlatformNetworkReviewModel(
      id: _asInt(json['network_id']),
      name: _asString(json['network_name']),
      networkUuid: _asString(json['network_uuid']),
      status: _asString(json['status']),
      statusLabel: _asString(json['status_label']),
      holderName: _asNullableString(json['network_holder_name']),
      phoneNumber: _asNullableString(json['network_phone_number']),
      email: _asNullableString(json['network_email']),
      address: _asNullableString(json['network_address']),
      governorate: _asNullableString(governorate['governorate_name']),
      directorate: _asNullableString(directorate['directorate_name']),
      createdAt: _asNullableString(json['created_at']),
      approvedAt: _asNullableString(json['approved_at']),
      rejectedAt: _asNullableString(json['rejected_at']),
      rejectionReason: _asNullableString(json['rejection_reason']),
      logoUrl: _asNullableString(json['network_profile_logo']),
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const <String, dynamic>{};
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _asString(dynamic value) => value?.toString() ?? '';

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }
}
