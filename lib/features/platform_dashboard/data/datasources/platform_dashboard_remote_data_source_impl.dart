import 'package:netsales_dashboard/core/constants/api_constants.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/api_service.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/datasources/platform_dashboard_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/models/platform_dashboard_overview_model.dart';

class PlatformDashboardRemoteDataSourceImpl
    implements PlatformDashboardRemoteDataSource {
  const PlatformDashboardRemoteDataSourceImpl();

  @override
  Future<PlatformDashboardOverviewModel> getOverview({
    required String period,
  }) async {
    final response = await ApiService.instance.get<Map<String, dynamic>>(
      ApiConstants.dashboardOverview,
      queryParameters: {'period': period},
      fromJson: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map) return Map<String, dynamic>.from(json);
        throw const FormatException(
          'تنسيق استجابة لوحة تحكم المنصة غير صالح.',
        );
      },
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر جلب بيانات لوحة تحكم المنصة.',
      );
    }

    return PlatformDashboardOverviewModel.fromJson(response.data!);
  }
}