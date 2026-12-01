import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class ApprovePlatformTrialRedemptionUseCase {
  const ApprovePlatformTrialRedemptionUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<OperationResult<void>> execute(int redemptionId) {
    return _repository.approveTrialRedemption(redemptionId);
  }
}
