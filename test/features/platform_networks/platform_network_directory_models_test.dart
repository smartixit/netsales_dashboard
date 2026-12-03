import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_agreement_model.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_event_model.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_relationship_model.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_directory_model.dart';

void main() {
  group('Platform network directory response models', () {
    test('maps NetworkResource identity, location and decision metadata', () {
      final model = PlatformNetworkDirectoryModel.fromJson({
        'network_id': 42,
        'network_uuid': 'NET-000042',
        'network_name': 'شبكة الاختبار',
        'network_holder_name': 'مالك الشبكة',
        'network_phone_number': '777000000',
        'network_email': 'owner@example.test',
        'network_address': 'شارع الوحدة',
        'status': 'REJECTED',
        'status_label': 'مرفوضة',
        'created_at': '2026-12-01 10:00:00',
        'approved_at': null,
        'rejected_at': '2026-12-02 09:30:00',
        'rejection_reason': 'بيانات التسجيل غير مكتملة',
        'governorate': {'governorate_name': 'صنعاء'},
        'directorate': {'directorate_name': 'السبعين'},
      });

      expect(model.id, 42);
      expect(model.networkUuid, 'NET-000042');
      expect(model.name, 'شبكة الاختبار');
      expect(model.holderName, 'مالك الشبكة');
      expect(model.phoneNumber, '777000000');
      expect(model.locationLabel, 'صنعاء · السبعين · شارع الوحدة');
      expect(model.logoUrl, isNull);
      expect(model.status, 'REJECTED');
      expect(model.rejectedAt, '2026-12-02 09:30:00');
      expect(model.rejectionReason, 'بيانات التسجيل غير مكتملة');
      expect(model.approvedAt, isNull);
    });

    test('maps NetworkPosResource and nested PosResource fields', () {
      final model = PlatformNetworkRelationshipModel.fromJson({
        'network_pos_id': 91,
        'network_id': 42,
        'pos_id': 13,
        'status': true,
        'created_at': '2026-12-01 11:00:00',
        'pos': {
          'pos_id': 13,
          'pos_uuid': 'POS-000013',
          'pos_name': 'نقطة البيع المركزية',
          'pos_holder_name': 'مالك النقطة',
          'pos_phone_number': '733000000',
          'pos_email': 'pos@example.test',
          'pos_address': 'شارع التحرير',
          'governorate': {'governorate_name': 'صنعاء'},
          'directorate': {'directorate_name': 'الوحدة'},
        },
      });

      expect(model.id, 91);
      expect(model.networkId, 42);
      expect(model.posId, 13);
      expect(model.isActive, isTrue);
      expect(model.posName, 'نقطة البيع المركزية');
      expect(model.posUuid, 'POS-000013');
      expect(model.locationLabel, 'صنعاء · الوحدة · شارع التحرير');
    });

    test('maps the agreement resource without assuming extra fields', () {
      final model = PlatformNetworkAgreementModel.fromJson({
        'agreement_id': 7,
        'network_pos_id': 91,
        'version': 3,
        'title': 'اتفاقية الربط',
        'reference': 'AGR-007',
        'terms': 'الشروط المعتمدة',
        'status': 'ACTIVE',
        'validity_state': 'VALID',
        'starts_at': '2026-12-01 00:00:00',
        'ends_at': '2027-12-01 00:00:00',
        'activated_at': '2026-12-01 10:00:00',
        'terminated_at': null,
      });

      expect(model.id, 7);
      expect(model.relationshipId, 91);
      expect(model.version, 3);
      expect(model.title, 'اتفاقية الربط');
      expect(model.reference, 'AGR-007');
      expect(model.validityState, 'VALID');
      expect(model.terminatedAt, isNull);
    });

    test('maps actor details from NetworkPosEventResource', () {
      final model = PlatformNetworkEventModel.fromJson({
        'event_id': 19,
        'network_pos_id': 91,
        'event_type': 'AGREEMENT_ACTIVATED',
        'payload': {'agreement_id': 7},
        'actor': {
          'user_id': 5,
          'user_full_name': 'مسؤول المنصة',
        },
        'created_at': '2026-12-01 12:00:00',
      });

      expect(model.id, 19);
      expect(model.relationshipId, 91);
      expect(model.eventType, 'AGREEMENT_ACTIVATED');
      expect(model.payload, {'agreement_id': 7});
      expect(model.actorName, 'مسؤول المنصة');
      expect(model.createdAt, '2026-12-01 12:00:00');
    });
  });
}
