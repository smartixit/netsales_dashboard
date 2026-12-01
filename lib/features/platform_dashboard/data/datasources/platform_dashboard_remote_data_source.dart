import 'package:netsales_dashboard/features/platform_dashboard/data/models/platform_dashboard_overview_model.dart';

abstract interface class PlatformDashboardRemoteDataSource {
  Future<PlatformDashboardOverviewModel> getOverview({
    required String period,
  });
}