import 'package:netsales_dashboard/features/platform_notifications/domain/entities/platform_notification_entity.dart';

class PlatformNotificationModel extends PlatformNotificationEntity {
  const PlatformNotificationModel({
    required super.id,
    required super.type,
    required super.title,
    required super.message,
    required super.isRead,
    super.typeLabel,
    super.imageUrl,
    super.createdAt,
    super.readAt,
  });

  factory PlatformNotificationModel.fromJson(Map<String, dynamic> json) {
    final id = _toInt(json['notification_id']);
    if (id <= 0) {
      throw const FormatException('معرّف الإشعار غير صالح.');
    }

    return PlatformNotificationModel(
      id: id,
      type: json['notification_type']?.toString() ?? 'UNKNOWN',
      typeLabel: _optionalString(json['notification_type_label']),
      title: json['notification_title']?.toString() ?? 'إشعار',
      message: json['notification_message']?.toString() ?? '',
      imageUrl: _optionalString(json['notification_image']),
      isRead: _toBool(json['is_read']),
      readAt: _toDate(json['read_at']),
      createdAt: _toDate(json['created_at']),
    );
  }

  static int _toInt(Object? value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(Object? value) =>
      value == true ||
      value == 1 ||
      value?.toString().toLowerCase() == 'true' ||
      value?.toString() == '1';

  static DateTime? _toDate(Object? value) {
    final raw = value?.toString();
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  static String? _optionalString(Object? value) {
    final raw = value?.toString().trim();
    return raw == null || raw.isEmpty ? null : raw;
  }
}
