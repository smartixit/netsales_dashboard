class PlatformSubscriptionEventEntity {
  const PlatformSubscriptionEventEntity({
    required this.eventType,
    required this.fromStatus,
    required this.toStatus,
    required this.occurredAt,
  });

  final String eventType;
  final String? fromStatus;
  final String? toStatus;
  final String occurredAt;
}
