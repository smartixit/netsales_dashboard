import 'package:get/get.dart';
import 'package:netsales_dashboard/core/di/register_lazy_if_absent.dart';
import 'package:netsales_dashboard/features/platform_notifications/data/datasources/platform_notification_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_notifications/data/datasources/platform_notification_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_notifications/data/repositories/platform_notification_repository_impl.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/repositories/platform_notification_repository.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/get_platform_notification_unread_count_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/get_recent_platform_notifications_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/mark_all_platform_notifications_read_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/mark_platform_notification_read_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/presentation/controllers/platform_notification_controller.dart';

class PlatformNotificationBinding {
  void dependencies() {
    registerLazyIfAbsent<PlatformNotificationRemoteDataSource>(
      () => const PlatformNotificationRemoteDataSourceImpl(),
    );
    registerLazyIfAbsent<PlatformNotificationRepository>(
      () => PlatformNotificationRepositoryImpl(Get.find()),
    );
    registerLazyIfAbsent<GetRecentPlatformNotificationsUseCase>(
      () => GetRecentPlatformNotificationsUseCase(Get.find()),
    );
    registerLazyIfAbsent<GetPlatformNotificationUnreadCountUseCase>(
      () => GetPlatformNotificationUnreadCountUseCase(Get.find()),
    );
    registerLazyIfAbsent<MarkPlatformNotificationReadUseCase>(
      () => MarkPlatformNotificationReadUseCase(Get.find()),
    );
    registerLazyIfAbsent<MarkAllPlatformNotificationsReadUseCase>(
      () => MarkAllPlatformNotificationsReadUseCase(Get.find()),
    );
    registerLazyIfAbsent<PlatformNotificationController>(
      () => PlatformNotificationController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
    );
  }
}
