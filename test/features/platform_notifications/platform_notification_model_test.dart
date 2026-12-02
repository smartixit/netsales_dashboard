import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_notifications/data/models/platform_notification_model.dart';

void main() {
  group('PlatformNotificationModel', () {
    test('parses the notification resource fields returned by the API', () {
      final notification = PlatformNotificationModel.fromJson({
        'notification_id': 42,
        'notification_type': 'NETWORK_APPROVED',
        'notification_type_label': 'اعتماد شبكة',
        'notification_title': 'تم اعتماد الشبكة',
        'notification_message': 'تم اعتماد طلب الشبكة بنجاح.',
        'notification_image': null,
        'is_read': false,
        'read_at': null,
        'created_at': '2026-12-02 10:30:00',
      });

      expect(notification.id, 42);
      expect(notification.type, 'NETWORK_APPROVED');
      expect(notification.typeLabel, 'اعتماد شبكة');
      expect(notification.title, 'تم اعتماد الشبكة');
      expect(notification.message, 'تم اعتماد طلب الشبكة بنجاح.');
      expect(notification.isRead, isFalse);
      expect(notification.createdAt, DateTime(2026, 12, 2, 10, 30));
    });

    test('accepts string identifiers and boolean wire values', () {
      final notification = PlatformNotificationModel.fromJson({
        'notification_id': '17',
        'notification_type': 'GENERAL_INFO',
        'notification_title': 'إعلان',
        'notification_message': 'رسالة النظام',
        'is_read': '1',
      });

      expect(notification.id, 17);
      expect(notification.isRead, isTrue);
    });

    test('rejects a resource without a valid notification id', () {
      expect(
        () => PlatformNotificationModel.fromJson({
          'notification_id': 0,
          'notification_title': 'إشعار',
        }),
        throwsFormatException,
      );
    });
  });
}
