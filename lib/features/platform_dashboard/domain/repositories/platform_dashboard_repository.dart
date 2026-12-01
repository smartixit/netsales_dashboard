import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';

abstract interface class PlatformDashboardRepository {
  Future<PlatformDashboardOverviewEntity> getOverview({
    required PlatformDashboardPeriod period,
  });
}
