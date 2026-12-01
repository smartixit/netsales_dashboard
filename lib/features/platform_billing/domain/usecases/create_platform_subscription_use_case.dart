import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class CreatePlatformSubscriptionUseCase {
  const CreatePlatformSubscriptionUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<OperationResult<PlatformSubscriptionPurchaseResultEntity>> execute({
    required int billingAccountId,
    required int priceId,
  }) {
    return _repository.createSubscription(
      billingAccountId: billingAccountId,
      priceId: priceId,
    );
  }
}
