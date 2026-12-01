import 'package:netsales_dashboard/core/enums/network_status.dart';

class PlatformNetworkReviewEntity {
  const PlatformNetworkReviewEntity({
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
    required this.approvedAt,
    required this.rejectedAt,
    required this.rejectionReason,
    required this.logoUrl,
  });

  final int id;
  final String name;
  final String networkUuid;
  final NetworkStatus status;
  final String statusLabel;
  final String? holderName;
  final String? phoneNumber;
  final String? email;
  final String? address;
  final String? governorate;
  final String? directorate;
  final String? createdAt;
  final String? approvedAt;
  final String? rejectedAt;
  final String? rejectionReason;
  final String? logoUrl;

  String get locationLabel => [
    if (governorate != null) governorate!,
    if (directorate != null) directorate!,
    if (address != null) address!,
  ].join(' · ');
}

class PlatformNetworkReviewPageEntity {
  const PlatformNetworkReviewPageEntity({
    required this.items,
    required this.nextCursor,
    required this.previousCursor,
  });

  final List<PlatformNetworkReviewEntity> items;
  final String? nextCursor;
  final String? previousCursor;
}
