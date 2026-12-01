import 'package:netsales_dashboard/core/enums/billing_plan_version_status.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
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
    final json = JsonParser.map(value);
    final version = JsonParser.map(json['current_version']);
    return PlatformBillingPlanModel(
      id: JsonParser.intValue(json['plan_id']),
      key: JsonParser.string(json['plan_key']),
      name: JsonParser.string(json['name']),
      description: JsonParser.nullableString(json['description']),
      isActive: JsonParser.boolean(json['is_active']),
      versionId: JsonParser.nullableInt(
        version['plan_version_id'],
      ),
      versionNumber: JsonParser.nullableInt(
        version['version_number'],
      ),
      versionStatus: BillingPlanVersionStatus.fromWire(
        JsonParser.nullableString(version['status']),
      ),
      prices: JsonParser.list(version['prices'])
          .map(PlatformBillingPriceModel.fromJson)
          .toList(growable: false),
      features: JsonParser.list(version['features'])
          .map((item) => JsonParser.string(
                JsonParser.map(item)['name'],
              ))
          .where((name) => name.isNotEmpty)
          .toList(growable: false),
    );
  }
}
