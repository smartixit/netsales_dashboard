import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class GetNetworkSubscriptionsUseCase {
  const GetNetworkSubscriptionsUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<List<PlatformSubscriptionEntity>> execute(int networkId) {
    return _repository.getNetworkSubscriptions(networkId);
  }
}
