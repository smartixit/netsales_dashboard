import 'package:netsales_dashboard/features/platform_notifications/domain/entities/platform_notification_entity.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/repositories/platform_notification_repository.dart';

class GetRecentPlatformNotificationsUseCase {
  const GetRecentPlatformNotificationsUseCase(this._repository);

  final PlatformNotificationRepository _repository;

  Future<List<PlatformNotificationEntity>> execute({int limit = 6}) =>
      _repository.getRecentNotifications(limit: limit);
}
