import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_agreement_entity.dart';

class PlatformNetworkAgreementModel extends PlatformNetworkAgreementEntity {
  const PlatformNetworkAgreementModel({
    required super.id,
    required super.relationshipId,
    required super.version,
    required super.title,
    super.reference,
    required super.terms,
    required super.status,
    required super.validityState,
    super.startsAt,
    super.endsAt,
    super.activatedAt,
    super.terminatedAt,
  });

  factory PlatformNetworkAgreementModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    return PlatformNetworkAgreementModel(
      id: JsonParser.intValue(json['agreement_id']),
      relationshipId: JsonParser.intValue(json['network_pos_id']),
      version: JsonParser.intValue(json['version']),
      title: JsonParser.string(json['title']),
      reference: JsonParser.nullableString(json['reference']),
      terms: JsonParser.string(json['terms']),
      status: JsonParser.string(json['status']),
      validityState: JsonParser.string(json['validity_state']),
      startsAt: JsonParser.nullableString(json['starts_at']),
      endsAt: JsonParser.nullableString(json['ends_at']),
      activatedAt: JsonParser.nullableString(json['activated_at']),
      terminatedAt: JsonParser.nullableString(json['terminated_at']),
    );
  }
}
