class PlatformNetworkEventEntity {
  const PlatformNetworkEventEntity({required this.id, required this.relationshipId, required this.eventType, this.payload, this.actorName, this.createdAt});
  final int id;
  final int relationshipId;
  final String eventType;
  final Map<String, dynamic>? payload;
  final String? actorName;
  final String? createdAt;
}
class PlatformNetworkEventsPageEntity {
  const PlatformNetworkEventsPageEntity({required this.items, required this.nextCursor, required this.previousCursor});
  final List<PlatformNetworkEventEntity> items;
  final String? nextCursor;
  final String? previousCursor;
}
