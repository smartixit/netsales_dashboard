import 'dart:async';

import 'package:get/get.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/notification_count_change_notifier.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/entities/platform_notification_entity.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/get_platform_notification_unread_count_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/get_recent_platform_notifications_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/mark_all_platform_notifications_read_use_case.dart';
import 'package:netsales_dashboard/features/platform_notifications/domain/usecases/mark_platform_notification_read_use_case.dart';

class PlatformNotificationController extends GetxController {
  PlatformNotificationController(
    this._getRecentNotifications,
    this._getUnreadCount,
    this._markAsRead,
    this._markAllAsRead,
  );

  final GetRecentPlatformNotificationsUseCase _getRecentNotifications;
  final GetPlatformNotificationUnreadCountUseCase _getUnreadCount;
  final MarkPlatformNotificationReadUseCase _markAsRead;
  final MarkAllPlatformNotificationsReadUseCase _markAllAsRead;
  final PermissionService _permissions = PermissionService.to;

  final RxList<PlatformNotificationEntity> notifications =
      <PlatformNotificationEntity>[].obs;
  final RxInt unreadCount = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool isMarkingAllRead = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString operationError = RxnString();
  final RxSet<int> markingNotificationIds = <int>{}.obs;

  StreamSubscription<void>? _changesSubscription;
  Timer? _refreshTimer;
  int _requestGeneration = 0;
  bool _refreshInProgress = false;

  bool get canViewNotifications =>
      _permissions.canPlatform(AppPermissions.notificationsView);

  @override
  void onInit() {
    super.onInit();
    if (!canViewNotifications) return;

    final notifier = NotificationCountChangeNotifier.instance;
    notifier.startObservingAppLifecycle();
    _changesSubscription = notifier.changes.listen(
      (_) => unawaited(refreshNotifications(silent: true)),
    );
    unawaited(refreshNotifications());
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => unawaited(refreshNotifications(silent: true)),
    );
  }

  void onPopoverOpened() {
    unawaited(refreshNotifications(silent: notifications.isNotEmpty));
  }

  Future<void> refreshNotifications({bool silent = false}) async {
    if (!canViewNotifications || isClosed || _refreshInProgress) return;

    _refreshInProgress = true;
    final generation = ++_requestGeneration;
    if (!silent && notifications.isEmpty) isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await Future.wait<dynamic>([
        _getRecentNotifications.execute(limit: 6),
        _getUnreadCount.execute(),
      ]);
      if (isClosed || generation != _requestGeneration) return;

      notifications.assignAll(result[0] as List<PlatformNotificationEntity>);
      unreadCount.value = result[1] as int;
    } catch (error) {
      if (!isClosed && generation == _requestGeneration) {
        errorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحديث مركز الإشعارات.',
        );
      }
    } finally {
      _refreshInProgress = false;
      if (!isClosed && generation == _requestGeneration) {
        isLoading.value = false;
      }
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    final index = notifications.indexWhere(
      (notification) => notification.id == notificationId,
    );
    if (index < 0 ||
        notifications[index].isRead ||
        !markingNotificationIds.add(notificationId)) {
      return;
    }

    operationError.value = null;
    try {
      await _markAsRead.execute(notificationId);
      final currentIndex = notifications.indexWhere(
        (notification) => notification.id == notificationId,
      );
      if (isClosed || currentIndex < 0) return;

      final wasUnread = !notifications[currentIndex].isRead;
      notifications[currentIndex] = notifications[currentIndex].copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );
      if (wasUnread && unreadCount.value > 0) unreadCount.value--;
    } catch (error) {
      if (!isClosed) {
        operationError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحديث حالة الإشعار.',
        );
      }
    } finally {
      markingNotificationIds.remove(notificationId);
    }
  }

  Future<void> markAllAsRead() async {
    if (unreadCount.value == 0 || isMarkingAllRead.value) return;

    isMarkingAllRead.value = true;
    operationError.value = null;
    try {
      await _markAllAsRead.execute();
      if (isClosed) return;

      final now = DateTime.now();
      notifications.assignAll(
        notifications
            .map(
              (notification) => notification.copyWith(
                isRead: true,
                readAt: notification.readAt ?? now,
              ),
            )
            .toList(growable: false),
      );
      unreadCount.value = 0;
    } catch (error) {
      if (!isClosed) {
        operationError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحديد الإشعارات كمقروءة.',
        );
      }
    } finally {
      if (!isClosed) isMarkingAllRead.value = false;
    }
  }

  @override
  void onClose() {
    _requestGeneration++;
    _refreshTimer?.cancel();
    _changesSubscription?.cancel();
    super.onClose();
  }
}
