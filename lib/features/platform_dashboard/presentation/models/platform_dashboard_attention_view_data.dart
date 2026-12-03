import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';

class PlatformDashboardAttentionViewData {
  const PlatformDashboardAttentionViewData({
    required this.key,
    required this.label,
    required this.count,
    required this.items,
  });

  final String key;
  final String label;
  final int count;
  final List<PlatformDashboardAttentionItemEntity> items;
}
