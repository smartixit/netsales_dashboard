import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';

class PlatformDashboardPeriodOption {
  const PlatformDashboardPeriodOption({
    required this.period,
    required this.label,
  });

  final PlatformDashboardPeriod period;
  final String label;
}
