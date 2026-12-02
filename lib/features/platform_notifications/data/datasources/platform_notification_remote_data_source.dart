import 'package:netsales_dashboard/features/platform_notifications/data/models/platform_notification_model.dart';

abstract interface class PlatformNotificationRemoteDataSource {
  Future<List<PlatformNotificationModel>> getRecentNotifications({
    required int limit,
  });

  Future<int> getUnreadCount();

  Future<void> markAsRead(int notificationId);

  Future<void> markAllAsRead();
}
