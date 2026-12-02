import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/entities/platform_notification_entity.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/repositories/platform_notification_repository.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/get_platform_notification_unread_count_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/get_recent_platform_notifications_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/mark_all_platform_notifications_read_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/mark_platform_notification_read_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/presentation/controllers/platform_notification_controller.dart';

void main() {
  final permissions = PermissionService.to;

  setUp(() {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [AppPermissions.notificationsView],
      isPlatformContext: true,
    );
  });

  tearDown(() => permissions.clear());

  test('loads recent notifications and the unread count from use cases', () async {
    final repository = _FakePlatformNotificationRepository();
    final controller = _createController(repository);

    await controller.refreshNotifications();

    expect(controller.notifications, hasLength(2));
    expect(controller.unreadCount.value, 2);
    expect(controller.notifications.first.title, 'اعتماد شبكة');

    controller.onClose();
  });

  test('updates the unread badge after marking one notification as read', () async {
    final repository = _FakePlatformNotificationRepository();
    final controller = _createController(repository);
    await controller.refreshNotifications();

    await controller.markNotificationAsRead(41);

    expect(repository.markedReadIds, [41]);
    expect(controller.notifications.first.isRead, isTrue);
    expect(controller.unreadCount.value, 1);

    controller.onClose();
  });


  test('does not double-decrement after a concurrent refresh reconciles a read', () async {
    final repository = _FakePlatformNotificationRepository();
    final markReadCompleter = Completer<void>();
    repository.markReadCompleter = markReadCompleter;
    final controller = _createController(repository);
    await controller.refreshNotifications();

    final markRead = controller.markNotificationAsRead(41);
    await Future<void>.delayed(Duration.zero);
    await controller.refreshNotifications();

    expect(controller.unreadCount.value, 1);
    expect(controller.notifications.first.isRead, isTrue);

    markReadCompleter.complete();
    await markRead;

    expect(controller.unreadCount.value, 1);

    controller.onClose();
  });

  test('marks the visible notifications as read after the bulk operation', () async {
    final repository = _FakePlatformNotificationRepository();
    final controller = _createController(repository);
    await controller.refreshNotifications();

    await controller.markAllAsRead();

    expect(repository.markAllReadCalls, 1);
    expect(controller.unreadCount.value, 0);
    expect(controller.notifications.every((item) => item.isRead), isTrue);

    controller.onClose();
  });
}

PlatformNotificationController _createController(
  _FakePlatformNotificationRepository repository,
) {
  return PlatformNotificationController(
    GetRecentPlatformNotificationsUseCase(repository),
    GetPlatformNotificationUnreadCountUseCase(repository),
    MarkPlatformNotificationReadUseCase(repository),
    MarkAllPlatformNotificationsReadUseCase(repository),
  );
}

class _FakePlatformNotificationRepository
    implements PlatformNotificationRepository {
  final List<int> markedReadIds = [];
  Completer<void>? markReadCompleter;
  int markAllReadCalls = 0;

  final List<PlatformNotificationEntity> _notifications = [
    const PlatformNotificationEntity(
      id: 41,
      type: 'NETWORK_APPROVED',
      typeLabel: 'عمليات الشبكة',
      title: 'اعتماد شبكة',
      message: 'تم اعتماد طلب تسجيل الشبكة.',
      isRead: false,
    ),
    const PlatformNotificationEntity(
      id: 42,
      type: 'SYSTEM_ANNOUNCEMENT',
      typeLabel: 'إعلان النظام',
      title: 'تحديث المنصة',
      message: 'تم تحديث خدمات المنصة.',
      isRead: false,
    ),
  ];

  @override
  Future<List<PlatformNotificationEntity>> getRecentNotifications({
    required int limit,
  }) async =>
      _notifications.take(limit).toList(growable: false);

  @override
  Future<int> getUnreadCount() async =>
      _notifications.where((item) => !item.isRead).length;

  @override
  Future<void> markAsRead(int notificationId) async {
    markedReadIds.add(notificationId);
    final index = _notifications.indexWhere((item) => item.id == notificationId);
    if (index >= 0) {
      _notifications[index] = _notifications[index].copyWith(
        isRead: true,
        readAt: DateTime(2026, 12, 2),
      );
    }
    await markReadCompleter?.future;
  }

  @override
  Future<void> markAllAsRead() async {
    markAllReadCalls++;
    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(
        isRead: true,
        readAt: DateTime(2026, 12, 2),
      );
    }
  }
}
