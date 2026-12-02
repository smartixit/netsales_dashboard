import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_event_entity.dart';

class PlatformNetworkEventModel extends PlatformNetworkEventEntity {
  const PlatformNetworkEventModel({
    required super.id,
    required super.relationshipId,
    required super.eventType,
    super.payload,
    super.actorName,
    super.createdAt,
  });

  factory PlatformNetworkEventModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    final actor = JsonParser.map(json['actor']);
    final rawPayload = json['payload'];
    return PlatformNetworkEventModel(
      id: JsonParser.intValue(json['event_id']),
      relationshipId: JsonParser.intValue(json['network_pos_id']),
      eventType: JsonParser.string(json['event_type']),
      payload: rawPayload is Map ? Map<String, dynamic>.from(rawPayload) : null,
      actorName: JsonParser.nullableString(actor['user_full_name']),
      createdAt: JsonParser.nullableString(json['created_at']),
    );
  }
}
