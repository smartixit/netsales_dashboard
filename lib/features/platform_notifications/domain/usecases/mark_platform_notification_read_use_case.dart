import 'package:netsales_dashboard/features/platform_notifications/domain/repositories/platform_notification_repository.dart';

class MarkPlatformNotificationReadUseCase {
  const MarkPlatformNotificationReadUseCase(this._repository);

  final PlatformNotificationRepository _repository;

  Future<void> execute(int notificationId) =>
      _repository.markAsRead(notificationId);
}
