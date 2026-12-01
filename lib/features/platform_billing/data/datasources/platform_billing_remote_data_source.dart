import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_plan_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_eligibility_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';

abstract interface class PlatformBillingRemoteDataSource {
  Future<List<PlatformBillingAccountEntity>> getNetworkAccounts(int networkId);

  Future<List<PlatformBillingCurrencyEntity>> getCurrencies();

  Future<List<PlatformBillingPlanEntity>> getPublishedPlans();

  Future<List<PlatformSubscriptionEntity>> getNetworkSubscriptions(int networkId);

  Future<OperationResult<PlatformBillingAccountEntity>> createNetworkAccount({
    required int networkId,
    required int currencyId,
  });

  Future<PlatformTrialEligibilityEntity> previewTrialEligibility({
    required int billingAccountId,
    required int priceId,
  });

  Future<OperationResult<PlatformSubscriptionPurchaseResultEntity>> createSubscription({
    required int billingAccountId,
    required int priceId,
  });

  Future<OperationResult<void>> approveTrialRedemption(int redemptionId);

  Future<PlatformSubscriptionPurchaseResultEntity> getSubscriptionDetails(
    int subscriptionId,
  );
}
