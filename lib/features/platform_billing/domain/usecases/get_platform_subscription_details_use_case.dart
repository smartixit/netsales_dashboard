import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class GetPlatformSubscriptionDetailsUseCase {
  const GetPlatformSubscriptionDetailsUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<PlatformSubscriptionPurchaseResultEntity> execute(int subscriptionId) {
    return _repository.getSubscriptionDetails(subscriptionId);
  }
}
