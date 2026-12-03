import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/core/enums/billing_interval.dart';
import 'package:netsales_dashboard/core/enums/billing_plan_version_status.dart';
import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_plan_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_price_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_invoice_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_records_page_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_eligibility_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/approve_platform_trial_redemption_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/create_network_billing_account_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/create_platform_subscription_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_network_billing_accounts_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_network_subscriptions_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_network_financial_records_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_platform_billing_currencies_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_platform_subscription_details_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_published_billing_plans_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/preview_platform_trial_eligibility_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

void main() {
  final permissions = PermissionService.to;

  setUp(() => permissions.clear());
  tearDown(() => permissions.clear());

  PlatformNetworkCommercialController createController(
    _FakePlatformBillingRepository repository,
  ) =>
      PlatformNetworkCommercialController(
        GetNetworkBillingAccountsUseCase(repository),
        GetPlatformBillingCurrenciesUseCase(repository),
        GetPublishedBillingPlansUseCase(repository),
        GetNetworkSubscriptionsUseCase(repository),
        CreateNetworkBillingAccountUseCase(repository),
        PreviewPlatformTrialEligibilityUseCase(repository),
        CreatePlatformSubscriptionUseCase(repository),
        ApprovePlatformTrialRedemptionUseCase(repository),
        GetPlatformSubscriptionDetailsUseCase(repository),
        GetNetworkFinancialRecordsUseCase(repository),
      );

  void bindPlatformPermissions({bool canPurchase = false}) {
    permissions.updateAccess(
      roleKey: 'SUPER_ADMIN',
      permissions: [
        AppPermissions.billingView,
        if (canPurchase) AppPermissions.billingCreateSubscription,
      ],
      isPlatformContext: true,
    );
  }

  group('PlatformNetworkCommercialController', () {
    test('trial preview performs no subscription creation side effect', () async {
      bindPlatformPermissions();
      final repository = _FakePlatformBillingRepository();
      final controller = createController(repository);

      await controller.load(41);
      controller.selectPlan(5);
      await controller.selectPrice(51);

      expect(repository.previewCalls, 1);
      expect(repository.previewedBillingAccountId, 71);
      expect(repository.previewedPriceId, 51);
      expect(repository.subscriptionCreationCalls, 0);
      expect(controller.trialPreview.value?.purchaseReady, isTrue);
      expect(controller.canCreateSubscription, isFalse);

      controller.onClose();
    });

    test('subscription creation requires permission and preserves backend message', () async {
      bindPlatformPermissions();
      final repository = _FakePlatformBillingRepository();
      final controller = createController(repository);

      await controller.load(41);
      controller.selectPlan(5);
      await controller.selectPrice(51);
      await controller.createSubscription();

      expect(repository.subscriptionCreationCalls, 0);
      expect(controller.operationMessage.value, isNull);

      permissions.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const [
          AppPermissions.billingView,
          AppPermissions.billingCreateSubscription,
        ],
        isPlatformContext: true,
      );

      await controller.createSubscription();

      expect(repository.subscriptionCreationCalls, 1);
      expect(controller.purchaseResult.value?.subscription.id, 901);
      expect(
        controller.operationMessage.value,
        'تم إنشاء الاشتراك من الباكيند.',
      );

      controller.onClose();
    });
  });
}

class _FakePlatformBillingRepository implements PlatformBillingRepository {
  int previewCalls = 0;
  int subscriptionCreationCalls = 0;
  int? previewedBillingAccountId;
  int? previewedPriceId;

  static const _currency = PlatformBillingCurrencyEntity(
    id: 1,
    code: 'YER',
    name: 'Yemeni Rial',
    nativeName: 'ريال يمني',
    symbol: 'ر.ي',
    decimalPlaces: 2,
    isActive: true,
  );

  static const _account = PlatformBillingAccountEntity(
    id: 71,
    accountNumber: 'BILL-00000071-YER',
    networkId: 41,
    networkName: 'شبكة الاختبار',
    legalName: null,
    billingEmail: null,
    status: BillingStatus.active,
    currency: _currency,
  );

  static const _price = PlatformBillingPriceEntity(
    id: 51,
    currency: _currency,
    unitAmount: '1,250.00',
    setupFee: '0.00',
    billingInterval: BillingInterval.month,
    billingIntervalLabel: 'شهري',
    intervalCount: 1,
    isActive: true,
  );

  static const _plan = PlatformBillingPlanEntity(
    id: 5,
    key: 'starter',
    name: 'Starter',
    description: null,
    isActive: true,
    versionId: 55,
    versionNumber: 1,
    versionStatus: BillingPlanVersionStatus.published,
    prices: [_price],
    features: [],
  );

  @override
  Future<List<PlatformBillingAccountEntity>> getNetworkAccounts(
    int networkId,
  ) async =>
      const [_account];

  @override
  Future<List<PlatformBillingCurrencyEntity>> getCurrencies() async =>
      const [_currency];

  @override
  Future<List<PlatformBillingPlanEntity>> getPublishedPlans() async =>
      const [_plan];

  @override
  Future<List<PlatformSubscriptionEntity>> getNetworkSubscriptions(
    int networkId,
  ) async =>
      const [];

  @override
  Future<PlatformBillingRecordsPageEntity> getNetworkFinancialRecords({
    required int networkId,
    required PlatformBillingRecordType type,
    String? cursor,
    String? search,
    String? status,
  }) async =>
      const PlatformBillingRecordsPageEntity(
        items: [],
        nextCursor: null,
        previousCursor: null,
      );

  @override
  Future<OperationResult<PlatformBillingAccountEntity>> createNetworkAccount({
    required int networkId,
    required int currencyId,
  }) async =>
      const OperationResult<PlatformBillingAccountEntity>(
        data: _account,
        message: 'تم إنشاء حساب الفوترة.',
      );

  @override
  Future<PlatformTrialEligibilityEntity> previewTrialEligibility({
    required int billingAccountId,
    required int priceId,
  }) async {
    previewCalls++;
    previewedBillingAccountId = billingAccountId;
    previewedPriceId = priceId;
    return const PlatformTrialEligibilityEntity(
      billingAccountId: 71,
      networkId: 41,
      networkName: 'شبكة الاختبار',
      planId: 5,
      planVersionId: 55,
      planName: 'Starter',
      priceId: 51,
      unitAmountMinor: 125000,
      setupFeeMinor: 0,
      currencyCode: 'YER',
      currencySymbol: 'ر.ي',
      decimalPlaces: 2,
      trialEligible: false,
      trialReasonCode: null,
      trialPolicy: null,
      dunningReady: true,
      purchaseReady: true,
      purchaseBlockers: [],
      existingSubscriptionId: null,
      existingSubscriptionStatus: null,
    );
  }

  @override
  Future<OperationResult<PlatformSubscriptionPurchaseResultEntity>> createSubscription({
    required int billingAccountId,
    required int priceId,
  }) async {
    subscriptionCreationCalls++;
    return const OperationResult<PlatformSubscriptionPurchaseResultEntity>(
      data: PlatformSubscriptionPurchaseResultEntity(
        subscription: PlatformSubscriptionEntity(
          id: 901,
          status: BillingStatus.incomplete,
          statusLabel: 'غير مكتمل',
          planName: 'Starter',
          currencyCode: 'YER',
          trialStart: null,
          trialEnd: null,
          currentPeriodEnd: null,
          trialRedemptionId: null,
          trialRedemptionStatus: null,
          trialDurationValue: null,
          trialDurationUnit: null,
          trialStartTrigger: null,
          trialRequiresManualApproval: false,
          trialEndBehavior: null,
          events: [],
        ),
        invoice: PlatformInvoiceEntity(
          id: 0,
          number: '',
          status: 'NONE',
          statusLabel: 'بدون فاتورة',
          currencyCode: 'YER',
          total: '0.00',
          paid: '0.00',
          remaining: '0.00',
          dueOn: null,
        ),
      ),
      message: 'تم إنشاء الاشتراك من الباكيند.',
    );
  }

  @override
  Future<OperationResult<void>> approveTrialRedemption(
    int redemptionId,
  ) async =>
      const OperationResult<void>(message: 'تم اعتماد التجربة.');

  @override
  Future<PlatformSubscriptionPurchaseResultEntity> getSubscriptionDetails(
    int subscriptionId,
  ) async =>
      const PlatformSubscriptionPurchaseResultEntity(
        subscription: PlatformSubscriptionEntity(
          id: 901,
          status: BillingStatus.incomplete,
          statusLabel: 'غير مكتمل',
          planName: 'Starter',
          currencyCode: 'YER',
          trialStart: null,
          trialEnd: null,
          currentPeriodEnd: null,
          trialRedemptionId: null,
          trialRedemptionStatus: null,
          trialDurationValue: null,
          trialDurationUnit: null,
          trialStartTrigger: null,
          trialRequiresManualApproval: false,
          trialEndBehavior: null,
          events: [],
        ),
        invoice: null,
      );
}
