import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class CreateNetworkBillingAccountUseCase {
  const CreateNetworkBillingAccountUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<OperationResult<PlatformBillingAccountEntity>> execute({
    required int networkId,
    required int currencyId,
  }) {
    return _repository.createNetworkAccount(
      networkId: networkId,
      currencyId: currencyId,
    );
  }
}
