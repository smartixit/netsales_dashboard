import 'package:netsales_dashboard/features/platform_notifications/domain/repositories/platform_notification_repository.dart';

class GetPlatformNotificationUnreadCountUseCase {
  const GetPlatformNotificationUnreadCountUseCase(this._repository);

  final PlatformNotificationRepository _repository;

  Future<int> execute() => _repository.getUnreadCount();
}
