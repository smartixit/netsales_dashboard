import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';

class PlatformNetworkRelationshipModel extends PlatformNetworkRelationshipEntity {
  const PlatformNetworkRelationshipModel({
    required super.id,
    required super.networkId,
    required super.posId,
    required super.isActive,
    required super.posName,
    required super.posUuid,
    super.posHolderName,
    super.posPhoneNumber,
    super.posEmail,
    super.posAddress,
    super.governorate,
    super.directorate,
    super.createdAt,
  });

  factory PlatformNetworkRelationshipModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    final pos = JsonParser.map(json['pos']);
    final governorate = JsonParser.map(pos['governorate']);
    final directorate = JsonParser.map(pos['directorate']);
    final rawStatus = json['status'];

    return PlatformNetworkRelationshipModel(
      id: JsonParser.intValue(json['network_pos_id']),
      networkId: JsonParser.intValue(json['network_id']),
      posId: JsonParser.intValue(json['pos_id']),
      isActive: rawStatus == true || rawStatus == 1 || rawStatus?.toString() == '1',
      posName: JsonParser.string(pos['pos_name']),
      posUuid: JsonParser.string(pos['pos_uuid']),
      posHolderName: JsonParser.nullableString(pos['pos_holder_name']),
      posPhoneNumber: JsonParser.nullableString(pos['pos_phone_number']),
      posEmail: JsonParser.nullableString(pos['pos_email']),
      posAddress: JsonParser.nullableString(pos['pos_address']),
      governorate: JsonParser.nullableString(governorate['governorate_name']),
      directorate: JsonParser.nullableString(directorate['directorate_name']),
      createdAt: JsonParser.nullableString(json['created_at']),
    );
  }
}
