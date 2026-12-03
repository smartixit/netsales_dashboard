import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_networks/data/models/platform_network_member_security_models.dart';

void main() {
  group('Platform network member security models', () {
    test('maps current-session metadata without exposing session secrets', () {
      final model = PlatformSecuritySessionModel.fromJson({
        'session_id': 81,
        'user_id': 42,
        'status': 'ACTIVE',
        'status_label': 'نشطة',
        'is_current': true,
        'ip_address': '192.0.2.11',
        'user_agent': 'NetSales Android',
        'device_uuid': 'device-uuid-42',
        'logged_at': '2026-12-03 10:00:00',
        'last_activity_at': '2026-12-03 10:05:00',
        'expires_at': '2026-12-04 10:00:00',
        'session_token': 'never-map-this-secret',
      });

      expect(model.id, 81);
      expect(model.status, 'ACTIVE');
      expect(model.isCurrent, isTrue);
      expect(model.ipAddress, '192.0.2.11');
      expect(model.deviceUuid, 'device-uuid-42');
      expect(model.expiresAt, '2026-12-04 10:00:00');
      expect(model.toString(), isNot(contains('never-map-this-secret')));
    });

    test('maps device identity and complete active and lifted ban history', () {
      final model = PlatformSecurityDeviceModel.fromJson({
        'device_id': 19,
        'device_uuid': 'android-device-19',
        'device_name': 'Primary Android',
        'device_type': 'ANDROID',
        'device_type_label': 'أندرويد',
        'status': 'ACTIVE',
        'status_label': 'نشط',
        'is_primary': true,
        'last_used_at': '2026-12-03 12:10:00',
        'security_bans': [
          {
            'ban_id': 301,
            'user_id': null,
            'device_id': 19,
            'banned_by': 3,
            'ban_type': 'TEMPORARY',
            'ban_type_label': 'مؤقت',
            'ban_reason': 'Security review',
            'is_active': true,
            'start_at': '2026-12-03 08:00:00',
            'end_at': '2026-12-05 08:00:00',
            'banned_by_user': {
              'user_id': 3,
              'user_full_name': 'Platform Admin',
            },
          },
          {
            'ban_id': 284,
            'user_id': null,
            'device_id': 19,
            'banned_by': 3,
            'ban_type': 'PERMANENT',
            'ban_type_label': 'دائم',
            'ban_reason': 'Previous incident',
            'is_active': false,
            'start_at': '2026-11-01 08:00:00',
            'end_at': '2026-11-02 08:00:00',
            'banned_by_user': {
              'user_id': 3,
              'user_full_name': 'Platform Admin',
            },
          },
        ],
      });

      expect(model.id, 19);
      expect(model.isPrimary, isTrue);
      expect(model.bans, hasLength(2));
      expect(model.bans.first.id, 301);
      expect(model.bans.first.isActive, isTrue);
      expect(model.bans.first.deviceId, 19);
      expect(model.bans.first.bannedByName, 'Platform Admin');
      expect(model.bans.last.id, 284);
      expect(model.bans.last.isActive, isFalse);
    });

    test('maps a user ban separately from device bans', () {
      final model = PlatformSecurityBanModel.fromJson({
        'ban_id': 401,
        'user_id': 42,
        'device_id': null,
        'ban_type': 'PERMANENT',
        'ban_type_label': 'دائم',
        'ban_reason': 'Policy violation',
        'is_active': true,
        'start_at': '2026-12-03 07:00:00',
        'end_at': null,
      });

      expect(model.id, 401);
      expect(model.userId, 42);
      expect(model.deviceId, isNull);
      expect(model.isActive, isTrue);
      expect(model.reason, 'Policy violation');
    });
  });
}
