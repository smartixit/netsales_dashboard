import 'package:netsales_dashboard/features/platform_billing/data/datasources/platform_billing_remote_data_source.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_plan_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_eligibility_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_records_page_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class PlatformBillingRepositoryImpl implements PlatformBillingRepository {
  const PlatformBillingRepositoryImpl(this._remoteDataSource);

  final PlatformBillingRemoteDataSource _remoteDataSource;

  @override
  Future<List<PlatformBillingAccountEntity>> getNetworkAccounts(int networkId) {
    return _remoteDataSource.getNetworkAccounts(networkId);
  }

  @override
  Future<List<PlatformBillingCurrencyEntity>> getCurrencies() {
    return _remoteDataSource.getCurrencies();
  }

  @override
  Future<List<PlatformBillingPlanEntity>> getPublishedPlans() {
    return _remoteDataSource.getPublishedPlans();
  }

  @override
  Future<List<PlatformSubscriptionEntity>> getNetworkSubscriptions(int networkId) {
    return _remoteDataSource.getNetworkSubscriptions(networkId);
  }

  @override
  Future<PlatformBillingRecordsPageEntity> getNetworkFinancialRecords({
    required int networkId,
    required PlatformBillingRecordType type,
    String? cursor,
    String? search,
    String? status,
  }) {
    return _remoteDataSource.getNetworkFinancialRecords(
      networkId: networkId,
      type: type,
      cursor: cursor,
      search: search,
      status: status,
    );
  }

  @override
  Future<OperationResult<PlatformBillingAccountEntity>> createNetworkAccount({
    required int networkId,
    required int currencyId,
  }) {
    return _remoteDataSource.createNetworkAccount(
      networkId: networkId,
      currencyId: currencyId,
    );
  }

  @override
  Future<PlatformTrialEligibilityEntity> previewTrialEligibility({
    required int billingAccountId,
    required int priceId,
  }) {
    return _remoteDataSource.previewTrialEligibility(
      billingAccountId: billingAccountId,
      priceId: priceId,
    );
  }

  @override
  Future<OperationResult<PlatformSubscriptionPurchaseResultEntity>> createSubscription({
    required int billingAccountId,
    required int priceId,
  }) {
    return _remoteDataSource.createSubscription(
      billingAccountId: billingAccountId,
      priceId: priceId,
    );
  }

  @override
  Future<OperationResult<void>> approveTrialRedemption(int redemptionId) {
    return _remoteDataSource.approveTrialRedemption(redemptionId);
  }

  @override
  Future<PlatformSubscriptionPurchaseResultEntity> getSubscriptionDetails(
    int subscriptionId,
  ) {
    return _remoteDataSource.getSubscriptionDetails(subscriptionId);
  }
}
