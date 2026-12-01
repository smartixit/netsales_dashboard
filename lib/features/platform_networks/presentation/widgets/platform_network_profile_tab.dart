import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkProfileTab extends StatelessWidget {
  const PlatformNetworkProfileTab({
    required this.network,
    super.key,
  });

  final PlatformNetworkReviewEntity network;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.only(top: 14, bottom: 12),
    child: FItemGroup(
      children: [
        FItem(
          title: const Text('اسم الشبكة'),
          subtitle: Text(network.name),
          prefix: const Icon(FIcons.network, size: 18),
        ),
        FItem(
          title: const Text('مالك الشبكة'),
          subtitle: Text(network.holderName ?? 'غير متاح'),
          prefix: const Icon(FIcons.userRound, size: 18),
        ),
        FItem(
          title: const Text('رقم هاتف الشبكة'),
          subtitle: Text(network.phoneNumber ?? 'غير متاح'),
          prefix: const Icon(FIcons.phone, size: 18),
        ),
        FItem(
          title: const Text('البريد الإلكتروني'),
          subtitle: Text(network.email ?? 'غير متاح'),
          prefix: const Icon(FIcons.mail, size: 18),
        ),
        FItem(
          title: const Text('الموقع الجغرافي'),
          subtitle: Text(
            [
              if (network.governorate != null) network.governorate!,
              if (network.directorate != null) network.directorate!,
              if (network.address != null) network.address!,
            ].join(' · ').isEmpty
                ? 'غير متاح'
                : [
                    if (network.governorate != null) network.governorate!,
                    if (network.directorate != null) network.directorate!,
                    if (network.address != null) network.address!,
                  ].join(' · '),
          ),
          prefix: const Icon(FIcons.mapPin, size: 18),
        ),
        FItem(
          title: const Text('تاريخ تقديم الطلب'),
          subtitle: Text(network.createdAt ?? 'غير متاح'),
          prefix: const Icon(FIcons.calendarClock, size: 18),
        ),
      ],
    ),
  );
}
