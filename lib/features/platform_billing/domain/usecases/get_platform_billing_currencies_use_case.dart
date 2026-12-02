import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class GetPlatformBillingCurrenciesUseCase {
  const GetPlatformBillingCurrenciesUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<List<PlatformBillingCurrencyEntity>> execute() {
    return _repository.getCurrencies();
  }
}
