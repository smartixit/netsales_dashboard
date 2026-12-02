class PlatformNetworkRelationshipEntity {
  const PlatformNetworkRelationshipEntity({required this.id, required this.networkId, required this.posId, required this.isActive, required this.posName, required this.posUuid, this.posHolderName, this.posPhoneNumber, this.posEmail, this.posAddress, this.governorate, this.directorate, this.createdAt});
  final int id;
  final int networkId;
  final int posId;
  final bool isActive;
  final String posName;
  final String posUuid;
  final String? posHolderName;
  final String? posPhoneNumber;
  final String? posEmail;
  final String? posAddress;
  final String? governorate;
  final String? directorate;
  final String? createdAt;
  String get statusLabel => isActive ? 'نشط' : 'غير نشط';
  String get locationLabel => [governorate, directorate, posAddress].whereType<String>().where((v) => v.isNotEmpty).join(' · ');
}
class PlatformNetworkRelationshipsPageEntity {
  const PlatformNetworkRelationshipsPageEntity({required this.items, required this.nextCursor, required this.previousCursor});
  final List<PlatformNetworkRelationshipEntity> items;
  final String? nextCursor;
  final String? previousCursor;
}
