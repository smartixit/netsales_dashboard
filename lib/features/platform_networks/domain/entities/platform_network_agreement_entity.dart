class PlatformNetworkAgreementEntity {
  const PlatformNetworkAgreementEntity({required this.id, required this.relationshipId, required this.version, required this.title, this.reference, required this.terms, required this.status, required this.validityState, this.startsAt, this.endsAt, this.activatedAt, this.terminatedAt});
  final int id;
  final int relationshipId;
  final int version;
  final String title;
  final String? reference;
  final String terms;
  final String status;
  final String validityState;
  final String? startsAt;
  final String? endsAt;
  final String? activatedAt;
  final String? terminatedAt;
}
class PlatformNetworkAgreementsPageEntity {
  const PlatformNetworkAgreementsPageEntity({required this.items, required this.nextCursor, required this.previousCursor});
  final List<PlatformNetworkAgreementEntity> items;
  final String? nextCursor;
  final String? previousCursor;
}
