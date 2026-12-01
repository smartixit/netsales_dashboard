import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_eligibility_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class PreviewPlatformTrialEligibilityUseCase {
  const PreviewPlatformTrialEligibilityUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<PlatformTrialEligibilityEntity> execute({
    required int billingAccountId,
    required int priceId,
  }) {
    return _repository.previewTrialEligibility(
      billingAccountId: billingAccountId,
      priceId: priceId,
    );
  }
}
