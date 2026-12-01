import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class GetNetworkBillingAccountsUseCase {
  const GetNetworkBillingAccountsUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<List<PlatformBillingAccountEntity>> execute(int networkId) {
    return _repository.getNetworkAccounts(networkId);
  }
}
