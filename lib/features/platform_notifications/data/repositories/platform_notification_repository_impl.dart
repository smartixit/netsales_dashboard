import 'package:netsales_dashboard/features/platform_notifications/data/datasources/platform_notification_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/entities/platform_notification_entity.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/repositories/platform_notification_repository.dart';

class PlatformNotificationRepositoryImpl
    implements PlatformNotificationRepository {
  const PlatformNotificationRepositoryImpl(this._remoteDataSource);

  final PlatformNotificationRemoteDataSource _remoteDataSource;

  @override
  Future<List<PlatformNotificationEntity>> getRecentNotifications({
    required int limit,
  }) async {
    final notifications = await _remoteDataSource.getRecentNotifications(
      limit: limit,
    );
    return notifications;
  }

  @override
  Future<int> getUnreadCount() => _remoteDataSource.getUnreadCount();

  @override
  Future<void> markAsRead(int notificationId) =>
      _remoteDataSource.markAsRead(notificationId);

  @override
  Future<void> markAllAsRead() => _remoteDataSource.markAllAsRead();
}
