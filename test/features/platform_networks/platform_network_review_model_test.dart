import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_review_model.dart';

void main() {
  group('PlatformNetworkReviewModel', () {
    test('maps the network review resource without inferring missing fields', () {
      final network = PlatformNetworkReviewModel.fromJson({
        'network_id': 42,
        'network_uuid': 'NET-000042',
        'network_name': 'شبكة الاختبار',
        'network_holder_name': 'مالك الشبكة',
        'network_phone_number': '777000000',
        'network_email': 'owner@example.test',
        'network_address': 'شارع الوحدة',
        'status': 'PENDING',
        'status_label': 'قيد المراجعة',
        'created_at': '2026-12-01T10:00:00+03:00',
        'governorate': {'governorate_name': 'صنعاء'},
        'directorate': {'directorate_name': 'السبعين'},
      });

      expect(network.id, 42);
      expect(network.networkUuid, 'NET-000042');
      expect(network.name, 'شبكة الاختبار');
      expect(network.holderName, 'مالك الشبكة');
      expect(network.status, NetworkStatus.pending);
      expect(network.statusLabel, 'قيد المراجعة');
      expect(network.locationLabel, 'صنعاء · السبعين · شارع الوحدة');
      expect(network.approvedAt, isNull);
      expect(network.rejectedAt, isNull);
      expect(network.rejectionReason, isNull);
    });

    test('handles omitted optional relationships and identifiers safely', () {
      final network = PlatformNetworkReviewModel.fromJson({
        'network_id': '9',
        'network_name': 'شبكة بدون بيانات إضافية',
        'status': 'PENDING',
      });

      expect(network.id, 9);
      expect(network.networkUuid, isEmpty);
      expect(network.locationLabel, isEmpty);
      expect(network.holderName, isNull);
      expect(network.phoneNumber, isNull);
    });

    test('maps unknown server states to the explicit unknown enum', () {
      final network = PlatformNetworkReviewModel.fromJson({
        'network_id': 10,
        'network_name': 'شبكة بحالة مستقبلية',
        'status': 'FUTURE_STATE',
      });

      expect(network.status, NetworkStatus.unknown);
    });
  });
}
