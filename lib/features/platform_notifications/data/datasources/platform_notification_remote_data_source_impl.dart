import 'package:netsales_dashboard/core/constants/api_constants.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/api_service.dart';
import 'package:netsales_dashboard/features/platform_notifications/data/datasources/platform_notification_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_notifications/data/models/platform_notification_model.dart';

class PlatformNotificationRemoteDataSourceImpl
    implements PlatformNotificationRemoteDataSource {
  const PlatformNotificationRemoteDataSourceImpl();

  @override
  Future<List<PlatformNotificationModel>> getRecentNotifications({
    required int limit,
  }) async {
    final response = await ApiService.instance.getList<PlatformNotificationModel>(
      ApiConstants.notificationsMy,
      perPage: limit,
      fromJson: (json) {
        if (json is Map<String, dynamic>) {
          return PlatformNotificationModel.fromJson(json);
        }
        if (json is Map) {
          return PlatformNotificationModel.fromJson(
            Map<String, dynamic>.from(json),
          );
        }
        throw const FormatException('بيانات الإشعار الواردة غير صالحة.');
      },
    );

    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر جلب إشعارات حساب المنصة.',
      );
    }

    return response.data ?? const [];
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await ApiService.instance.get<Map<String, dynamic>>(
      ApiConstants.notificationsUnreadCount,
      fromJson: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map) return Map<String, dynamic>.from(json);
        throw const FormatException('تنسيق عداد الإشعارات غير صالح.');
      },
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر جلب عدد الإشعارات غير المقروءة.',
      );
    }

    final value = response.data!['unread_count'];
    final count = value is int
        ? value
        : int.tryParse(value?.toString() ?? '');
    if (count == null || count < 0) {
      throw const FormatException('قيمة عداد الإشعارات الواردة غير صالحة.');
    }
    return count;
  }

  @override
  Future<void> markAsRead(int notificationId) async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.notificationMarkAsRead(notificationId),
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحديث حالة الإشعار.',
      );
    }
  }

  @override
  Future<void> markAllAsRead() async {
    final response = await ApiService.instance.post<dynamic>(
      ApiConstants.notificationsMarkAllRead,
    );
    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحديد الإشعارات كمقروءة.',
      );
    }
  }
}
