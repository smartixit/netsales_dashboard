import 'package:netsales_dashboard/core/enums/billing_plan_version_status.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_price_entity.dart';

class PlatformBillingPlanEntity {
  const PlatformBillingPlanEntity({
    required this.id,
    required this.key,
    required this.name,
    required this.description,
    required this.isActive,
    required this.versionId,
    required this.versionNumber,
    required this.versionStatus,
    required this.prices,
    required this.features,
  });

  final int id;
  final String key;
  final String name;
  final String? description;
  final bool isActive;
  final int? versionId;
  final int? versionNumber;
  final BillingPlanVersionStatus versionStatus;
  final List<PlatformBillingPriceEntity> prices;
  final List<String> features;
}
