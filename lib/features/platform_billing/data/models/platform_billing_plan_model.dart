import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_price_model.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_plan_entity.dart';

class PlatformBillingPlanModel extends PlatformBillingPlanEntity {
  const PlatformBillingPlanModel({
    required super.id,
    required super.key,
    required super.name,
    required super.description,
    required super.isActive,
    required super.versionId,
    required super.versionNumber,
    required super.versionStatus,
    required super.prices,
    required super.features,
  });

  factory PlatformBillingPlanModel.fromJson(dynamic value) {
    final json = PlatformBillingJson.map(value);
    final version = PlatformBillingJson.map(json['current_version']);
    return PlatformBillingPlanModel(
      id: PlatformBillingJson.integer(json['plan_id']),
      key: PlatformBillingJson.string(json['plan_key']),
      name: PlatformBillingJson.string(json['name']),
      description: PlatformBillingJson.nullableString(json['description']),
      isActive: PlatformBillingJson.boolean(json['is_active']),
      versionId: PlatformBillingJson.nullableInteger(
        version['plan_version_id'],
      ),
      versionNumber: PlatformBillingJson.nullableInteger(
        version['version_number'],
      ),
      versionStatus: PlatformBillingJson.nullableString(version['status']),
      prices: PlatformBillingJson.list(version['prices'])
          .map(PlatformBillingPriceModel.fromJson)
          .toList(growable: false),
      features: PlatformBillingJson.list(version['features'])
          .map((item) => PlatformBillingJson.string(
                PlatformBillingJson.map(item)['name'],
              ))
          .where((name) => name.isNotEmpty)
          .toList(growable: false),
    );
  }
}
