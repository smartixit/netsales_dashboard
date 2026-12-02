import 'package:netsales_dashboard/features/platform_notifications/domain/repositories/platform_notification_repository.dart';

class MarkAllPlatformNotificationsReadUseCase {
  const MarkAllPlatformNotificationsReadUseCase(this._repository);

  final PlatformNotificationRepository _repository;

  Future<void> execute() => _repository.markAllAsRead();
}
