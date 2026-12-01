import 'package:netsales_dashboard/features/platform_dashboard/data/datasources/platform_dashboard_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/repositories/platform_dashboard_repository.dart';

class PlatformDashboardRepositoryImpl
    implements PlatformDashboardRepository {
  const PlatformDashboardRepositoryImpl(this._remoteDataSource);

  final PlatformDashboardRemoteDataSource _remoteDataSource;

  @override
  Future<PlatformDashboardOverviewEntity> getOverview({
    required PlatformDashboardPeriod period,
  }) {
    return _remoteDataSource.getOverview(period: period.value);
  }
}