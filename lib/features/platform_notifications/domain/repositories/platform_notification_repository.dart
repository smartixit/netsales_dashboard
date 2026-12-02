import 'package:netsales_dashboard/features/platform_notifications/domain/entities/platform_notification_entity.dart';

abstract interface class PlatformNotificationRepository {
  Future<List<PlatformNotificationEntity>> getRecentNotifications({
    required int limit,
  });

  Future<int> getUnreadCount();

  Future<void> markAsRead(int notificationId);

  Future<void> markAllAsRead();
}
