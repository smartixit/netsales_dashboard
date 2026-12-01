import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_plan_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class GetPublishedBillingPlansUseCase {
  const GetPublishedBillingPlansUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<List<PlatformBillingPlanEntity>> execute() {
    return _repository.getPublishedPlans();
  }
}
