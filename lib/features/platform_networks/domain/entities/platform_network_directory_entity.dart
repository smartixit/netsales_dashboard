/// Read-only representation of a registered platform Network.
class PlatformNetworkDirectoryEntity {
  const PlatformNetworkDirectoryEntity({
    required this.id,
    required this.name,
    required this.networkUuid,
    required this.status,
    required this.statusLabel,
    required this.holderName,
    required this.phoneNumber,
    required this.email,
    required this.address,
    required this.governorate,
    required this.directorate,
    required this.createdAt,
    required this.logoUrl,
    this.approvedAt,
    this.rejectedAt,
    this.rejectionReason,
  });

  final int id;
  final String name;
  final String networkUuid;
  final String status;
  final String statusLabel;
  final String? holderName;
  final String? phoneNumber;
  final String? email;
  final String? address;
  final String? governorate;
  final String? directorate;
  final String? createdAt;
  final String? logoUrl;

  /// Decision metadata is returned by NetworkResource even in the directory
  /// response; the detail dossier can therefore show the recorded lifecycle.
  final String? approvedAt;
  final String? rejectedAt;
  final String? rejectionReason;

  String get locationLabel => [governorate, directorate, address]
      .where((value) => value?.trim().isNotEmpty == true)
      .map((value) => value!.trim())
      .join(' · ');
}
