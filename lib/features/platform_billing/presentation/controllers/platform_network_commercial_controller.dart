import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_network_financial_records_use_case.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/enums/billing_plan_version_status.dart';
import 'package:netsales_dashboard/core/enums/billing_purchase_blocker.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_status.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_start_trigger.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_plan_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_price_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_eligibility_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/approve_platform_trial_redemption_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/create_network_billing_account_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/create_platform_subscription_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_network_billing_accounts_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_network_subscriptions_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_platform_billing_currencies_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_platform_subscription_details_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/get_published_billing_plans_use_case.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/usecases/preview_platform_trial_eligibility_use_case.dart';

class PlatformNetworkCommercialController extends GetxController {
  PlatformNetworkCommercialController(
    this._getAccounts,
    this._getCurrencies,
    this._getPlans,
    this._getSubscriptions,
    this._createAccount,
    this._previewTrial,
    this._createSubscription,
    this._approveTrial,
    this._getSubscriptionDetails,
    this._getFinancialRecords,
  );

  final GetNetworkBillingAccountsUseCase _getAccounts;
  final GetPlatformBillingCurrenciesUseCase _getCurrencies;
  final GetPublishedBillingPlansUseCase _getPlans;
  final GetNetworkSubscriptionsUseCase _getSubscriptions;
  final CreateNetworkBillingAccountUseCase _createAccount;
  final PreviewPlatformTrialEligibilityUseCase _previewTrial;
  final CreatePlatformSubscriptionUseCase _createSubscription;
  final ApprovePlatformTrialRedemptionUseCase _approveTrial;
  final GetPlatformSubscriptionDetailsUseCase _getSubscriptionDetails;
  final GetNetworkFinancialRecordsUseCase _getFinancialRecords;
  final PermissionService _permissions = PermissionService.to;

  final RxList<PlatformBillingAccountEntity> accounts =
      <PlatformBillingAccountEntity>[].obs;
  final RxList<PlatformBillingCurrencyEntity> currencies =
      <PlatformBillingCurrencyEntity>[].obs;
  final RxList<PlatformBillingPlanEntity> plans =
      <PlatformBillingPlanEntity>[].obs;
  final RxList<PlatformSubscriptionEntity> subscriptions =
      <PlatformSubscriptionEntity>[].obs;
  final RxList<PlatformBillingRecordEntity> financialRecords =
      <PlatformBillingRecordEntity>[].obs;
  final Rx<PlatformBillingRecordType> financialRecordType =
      PlatformBillingRecordType.invoices.obs;
  final RxnString financialRecordsNextCursor = RxnString();
  final RxnString financialRecordsPreviousCursor = RxnString();
  final RxnString financialRecordsError = RxnString();
  final RxBool isLoadingFinancialRecords = false.obs;
  final RxBool isLoadingMoreFinancialRecords = false.obs;

  final Rxn<PlatformBillingAccountEntity> selectedAccount =
      Rxn<PlatformBillingAccountEntity>();
  final Rxn<PlatformBillingPlanEntity> selectedPlan =
      Rxn<PlatformBillingPlanEntity>();
  final Rxn<PlatformBillingPriceEntity> selectedPrice =
      Rxn<PlatformBillingPriceEntity>();
  final Rxn<PlatformTrialEligibilityEntity> trialPreview =
      Rxn<PlatformTrialEligibilityEntity>();
  final Rxn<PlatformSubscriptionPurchaseResultEntity> purchaseResult =
      Rxn<PlatformSubscriptionPurchaseResultEntity>();

  final RxnInt selectedAccountId = RxnInt();
  final RxnInt selectedCurrencyId = RxnInt();
  final RxnInt selectedPlanId = RxnInt();
  final RxnInt selectedPriceId = RxnInt();
  final RxnString errorMessage = RxnString();
  final RxnString operationError = RxnString();
  final RxnString operationMessage = RxnString();

  final RxBool isLoading = false.obs;
  final RxBool isCreatingAccount = false.obs;
  final RxBool isPreviewing = false.obs;
  final RxBool isPurchasing = false.obs;
  final RxBool isApprovingTrial = false.obs;
  final RxBool hasLoaded = false.obs;

  int? _networkId;
  int _loadGeneration = 0;
  int _financialRecordsGeneration = 0;
  String? _financialRecordsCursor;
  final Set<PlatformBillingRecordType> _loadedFinancialRecordTypes = {};

  bool get canViewBilling => _permissions.canPlatform(AppPermissions.billingView);
  bool get canCreateAccount => _permissions.canPlatform(AppPermissions.billingCreateAccount);
  bool get canCreateSubscription =>
      _permissions.canPlatform(AppPermissions.billingCreateSubscription);
  bool get canApproveTrial =>
      _permissions.canPlatform(AppPermissions.billingApproveTrialRedemption);

  Map<String, int> get accountOptions => {
    for (final account in accounts)
      '${account.accountNumber} · ${account.currency?.code ?? 'عملة غير محددة'}':
          account.id,
  };

  Map<String, int> get currencyOptions => {
    for (final currency in currencies.where((item) => item.isActive))
      '${currency.nativeName ?? currency.name} · ${currency.code}':
          currency.id,
  };

  List<PlatformBillingPlanEntity> get availablePlans => plans
      .where(
        (plan) =>
            plan.isActive &&
            plan.versionStatus == BillingPlanVersionStatus.published &&
            plan.prices.any(
              (price) =>
                  price.isActive &&
                  (selectedAccount.value?.currency == null ||
                      price.currency?.id ==
                          selectedAccount.value?.currency?.id),
            ),
      )
      .toList(growable: false);

  Map<String, int> get planOptions => {
    for (final plan in availablePlans)
      '${plan.name} · الإصدار ${plan.versionNumber ?? '—'}': plan.id,
  };

  List<PlatformBillingPriceEntity> get availablePrices =>
      selectedPlan.value?.prices
          .where(
            (price) =>
                price.isActive &&
                (selectedAccount.value?.currency == null ||
                    price.currency?.id == selectedAccount.value?.currency?.id),
          )
          .toList(growable: false) ??
      const [];

  Map<String, int> get priceOptions => {
    for (final price in availablePrices)
      '${price.unitAmount} ${price.currency?.code ?? ''} · ${price.billingIntervalLabel}':
          price.id,
  };

  List<PlatformSubscriptionEntity> get pendingTrialApprovals => subscriptions
      .where(
        (subscription) =>
            subscription.trialRedemptionStatus == BillingTrialRedemptionStatus.pendingApproval &&
            subscription.trialRedemptionId != null,
      )
      .toList(growable: false);

  List<String> get purchaseBlockerLabels =>
      (trialPreview.value?.purchaseBlockers ?? const <BillingPurchaseBlocker>[])
          .map((blocker) =>
              EnumPresentationRegistry.resolveBillingPurchaseBlocker(blocker).label,)
          .toList(growable: false);

  String get selectedAccountLabel =>
      selectedAccount.value == null
          ? '—'
          : '${selectedAccount.value!.accountNumber} · ${selectedAccount.value!.currency?.code ?? ''}';

  String get selectedPlanLabel =>
      selectedPlan.value == null
          ? '—'
          : '${selectedPlan.value!.name} · الإصدار ${selectedPlan.value!.versionNumber ?? '—'}';

  String get selectedPriceLabel =>
      selectedPrice.value == null
          ? '—'
          : '${selectedPrice.value!.unitAmount} ${selectedPrice.value!.currency?.code ?? ''} · ${selectedPrice.value!.billingIntervalLabel}';

  String get trialEligibilityModeLabel {
    final mode = trialPreview.value?.trialPolicy?.eligibilityMode;
    if (mode == null) return 'لا يوجد نمط أهلية محدد.';
    return EnumPresentationRegistry.resolveBillingTrialEligibilityMode(
      mode,
    ).label;
  }

  String get trialRedemptionScopeLabel {
    final scope = trialPreview.value?.trialPolicy?.redemptionScope;
    if (scope == null) return 'لا يوجد نطاق استرداد محدد.';
    return EnumPresentationRegistry.resolveBillingTrialRedemptionScope(
      scope,
    ).label;
  }

  String get trialEntitlementModeLabel {
    final mode = trialPreview.value?.trialPolicy?.entitlementMode;
    if (mode == null) return 'لا يوجد نمط استحقاق محدد.';
    return EnumPresentationRegistry.resolveBillingTrialEntitlementMode(
      mode,
    ).label;
  }

  String get trialManualApprovalLabel =>
      trialPreview.value?.trialPolicy?.requiresManualApproval == true
          ? 'تتطلب موافقة مسؤول المنصة بعد إنشاء الاشتراك.'
          : trialPreview.value?.trialPolicy == null
              ? 'لا توجد سياسة تجربة صالحة.'
              : 'لا تتطلب موافقة يدوية وفق السياسة المنشورة.';

  bool get hasTrialPolicy => trialPreview.value?.trialPolicy != null;

  String get trialEligibilityLabel {
    final reason = trialPreview.value?.trialReasonCode;
    if (reason == null) {
      return hasTrialPolicy
          ? 'هذه الشبكة مؤهلة للتجربة وفق السياسة المنشورة.'
          : 'لم يُرجع محرك Billing سياسة تجربة قابلة للتطبيق.';
    }
    return EnumPresentationRegistry.resolveBillingTrialEligibilityReason(
      reason,
    ).label;
  }

  String get trialDurationLabel {
    final policy = trialPreview.value?.trialPolicy;
    if (policy == null) return 'لا توجد تجربة تنطبق على هذا السعر.';
    final presentation = EnumPresentationRegistry.resolveBillingTrialDurationUnit(
      policy.durationUnit,
    );
    return '${policy.durationValue} ${presentation.label}';
  }

  String get trialStartTriggerLabel {
    final trigger = trialPreview.value?.trialPolicy?.startTrigger;
    if (trigger == null) return 'لا توجد سياسة تجربة قابلة للتطبيق.';
    return EnumPresentationRegistry.resolveBillingTrialStartTrigger(
      trigger,
    ).label;
  }

  String get trialEndBehaviorLabel {
    final behavior = trialPreview.value?.trialPolicy?.endBehavior;
    if (behavior == null) return 'لا توجد سياسة تجربة قابلة للتطبيق.';
    return EnumPresentationRegistry.resolveBillingTrialEndBehavior(
      behavior,
    ).label;
  }

  String trialRedemptionStatusLabel(PlatformSubscriptionEntity subscription) {
    final status = subscription.trialRedemptionStatus;
    if (status == null) return 'لا توجد تجربة مرتبطة';
    return EnumPresentationRegistry.resolveBillingTrialRedemptionStatus(status).label;
  }

  String trialApprovalPlanName(int subscriptionId) =>
      _firstOrNull(
        subscriptions,
        (item) => item.id == subscriptionId,
      )?.planName ??
      'الاشتراك';

  String trialApprovalImpactLabel(int subscriptionId) {
    final subscription = _firstOrNull(
      subscriptions,
      (item) => item.id == subscriptionId,
    );
    return subscription?.trialStartTrigger == BillingTrialStartTrigger.firstActivation
        ? 'ستُعتمد التجربة الآن، لكن مدة التجربة لن تبدأ إلا عند أول تفعيل فعلي.'
        : 'ستُعتمد التجربة وفق سياسة الشراء، وقد يبدأ احتسابها مباشرة بعد الموافقة.';
  }

  Future<void> load(int networkId, {bool force = false}) async {
    if (!canViewBilling) {
      clear();
      return;
    }
    if (!force && hasLoaded.value && _networkId == networkId) return;

    final generation = ++_loadGeneration;
    _networkId = networkId;
    isLoading.value = true;
    errorMessage.value = null;
    operationError.value = null;
    operationMessage.value = null;
    selectedAccount.value = null;
    selectedAccountId.value = null;
    selectedCurrencyId.value = null;
    selectedPlan.value = null;
    selectedPlanId.value = null;
    selectedPrice.value = null;
    selectedPriceId.value = null;
    trialPreview.value = null;
    purchaseResult.value = null;

    try {
      final results = await Future.wait<dynamic>([
        _getAccounts.execute(networkId),
        _getCurrencies.execute(),
        _getPlans.execute(),
        _getSubscriptions.execute(networkId),
      ]);
      if (isClosed || generation != _loadGeneration) return;

      accounts.assignAll(results[0] as List<PlatformBillingAccountEntity>);
      currencies.assignAll(
        (results[1] as List<PlatformBillingCurrencyEntity>)
            .where((currency) => currency.isActive),
      );
      plans.assignAll(results[2] as List<PlatformBillingPlanEntity>);
      subscriptions.assignAll(
        results[3] as List<PlatformSubscriptionEntity>,
      );
      hasLoaded.value = true;
      _loadedFinancialRecordTypes.clear();
      unawaited(loadFinancialRecords());

      if (accounts.length == 1) {
        selectAccount(accounts.first.id);
      }
    } catch (error) {
      if (isClosed || generation != _loadGeneration) return;
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل الإعداد التجاري للشبكة.',
      );
    } finally {
      if (!isClosed && generation == _loadGeneration) {
        isLoading.value = false;
      }
    }
  }

  Future<void> selectFinancialRecordType(
    PlatformBillingRecordType type,
  ) async {
    if (financialRecordType.value == type) return;
    financialRecordType.value = type;
    financialRecords.clear();
    financialRecordsNextCursor.value = null;
    financialRecordsPreviousCursor.value = null;
    financialRecordsError.value = null;
    _financialRecordsCursor = null;
    await loadFinancialRecords();
  }

  Future<void> loadFinancialRecords({
    String? cursor,
    bool append = false,
    bool force = false,
  }) async {
    final networkId = _networkId;
    final type = financialRecordType.value;
    if (networkId == null || !canViewBilling || isClosed) return;
    if (!force && !append && _loadedFinancialRecordTypes.contains(type)) {
      return;
    }

    final generation = ++_financialRecordsGeneration;
    if (append) {
      isLoadingMoreFinancialRecords.value = true;
    } else {
      isLoadingFinancialRecords.value = true;
      financialRecordsError.value = null;
    }

    try {
      final page = await _getFinancialRecords.execute(
        networkId: networkId,
        type: type,
        cursor: cursor,
      );
      if (isClosed ||
          generation != _financialRecordsGeneration ||
          _networkId != networkId ||
          financialRecordType.value != type) {
        return;
      }

      if (append) {
        financialRecords.addAll(page.items);
      } else {
        financialRecords.assignAll(page.items);
      }
      financialRecordsNextCursor.value = page.nextCursor;
      financialRecordsPreviousCursor.value = page.previousCursor;
      _financialRecordsCursor = cursor;
      _loadedFinancialRecordTypes.add(type);
    } catch (error) {
      if (!isClosed && generation == _financialRecordsGeneration) {
        financialRecordsError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل السجل المالي للشبكة.',
        );
      }
    } finally {
      if (!isClosed && generation == _financialRecordsGeneration) {
        isLoadingFinancialRecords.value = false;
        isLoadingMoreFinancialRecords.value = false;
      }
    }
  }

  Future<void> loadMoreFinancialRecords() async {
    final cursor = financialRecordsNextCursor.value;
    if (cursor == null || isLoadingFinancialRecords.value ||
        isLoadingMoreFinancialRecords.value) {
      return;
    }
    await loadFinancialRecords(cursor: cursor, append: true);
  }

  Future<void> refreshFinancialRecords() async {
    _loadedFinancialRecordTypes.remove(financialRecordType.value);
    financialRecords.clear();
    financialRecordsNextCursor.value = null;
    financialRecordsPreviousCursor.value = null;
    _financialRecordsCursor = null;
    await loadFinancialRecords(force: true);
  }

  Future<void> reload() async {
    final networkId = _networkId;
    if (networkId == null) return;
    await load(networkId, force: true);
  }

  void selectCurrency(int? currencyId) {
    selectedCurrencyId.value = currencyId;
  }

  void selectAccount(int? accountId) {
    selectedAccount.value = _firstOrNull(
      accounts,
      (account) => account.id == accountId,
    );
    selectedAccountId.value = selectedAccount.value?.id;
    selectedPlan.value = null;
    selectedPlanId.value = null;
    selectedPrice.value = null;
    selectedPriceId.value = null;
    trialPreview.value = null;
    purchaseResult.value = null;
  }

  void selectPlan(int? planId) {
    selectedPlan.value = _firstOrNull(
      availablePlans,
      (plan) => plan.id == planId,
    );
    selectedPlanId.value = selectedPlan.value?.id;
    selectedPrice.value = null;
    selectedPriceId.value = null;
    trialPreview.value = null;
    purchaseResult.value = null;
  }

  Future<void> selectPrice(int? priceId) async {
    selectedPrice.value = _firstOrNull(
      availablePrices,
      (price) => price.id == priceId,
    );
    selectedPriceId.value = selectedPrice.value?.id;
    trialPreview.value = null;
    purchaseResult.value = null;

    if (selectedPrice.value == null || selectedAccount.value == null) return;
    await previewSelectedPrice();
  }

  Future<void> createAccount() async {
    final networkId = _networkId;
    final currencyId = selectedCurrencyId.value;
    if (networkId == null ||
        currencyId == null ||
        !canCreateAccount ||
        isCreatingAccount.value) {
      return;
    }

    final generation = _loadGeneration;
    try {
      isCreatingAccount.value = true;
      operationError.value = null;
      operationMessage.value = null;

      final result = await _createAccount.execute(
        networkId: networkId,
        currencyId: currencyId,
      );
      final account = result.data!;
      if (isClosed || generation != _loadGeneration || _networkId != networkId) {
        return;
      }

      if (!accounts.any((item) => item.id == account.id)) {
        accounts.add(account);
      }
      selectedAccount.value = account;
      selectedAccountId.value = account.id;
      selectedCurrencyId.value = account.currency?.id ?? currencyId;
      operationMessage.value = result.message;
    } catch (error) {
      if (isClosed) return;
      operationError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر إنشاء حساب الفوترة.',
      );
    } finally {
      if (!isClosed && generation == _loadGeneration) {
        isCreatingAccount.value = false;
      }
    }
  }

  Future<void> previewSelectedPrice() async {
    final account = selectedAccount.value;
    final price = selectedPrice.value;
    if (account == null || price == null || !canViewBilling) return;

    final generation = _loadGeneration;
    try {
      isPreviewing.value = true;
      operationError.value = null;
      operationMessage.value = null;

      final preview = await _previewTrial.execute(
        billingAccountId: account.id,
        priceId: price.id,
      );
      if (isClosed ||
          generation != _loadGeneration ||
          selectedAccount.value?.id != account.id ||
          selectedPrice.value?.id != price.id) {
        return;
      }
      trialPreview.value = preview;
    } catch (error) {
      if (isClosed) return;
      operationError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر معاينة أهلية التجربة وجاهزية الشراء.',
      );
    } finally {
      if (!isClosed && generation == _loadGeneration) {
        isPreviewing.value = false;
      }
    }
  }

  Future<void> createSubscription() async {
    final account = selectedAccount.value;
    final price = selectedPrice.value;
    final preview = trialPreview.value;
    if (account == null ||
        price == null ||
        preview == null ||
        !preview.purchaseReady ||
        !canCreateSubscription ||
        isPurchasing.value) {
      return;
    }

    final generation = _loadGeneration;
    try {
      isPurchasing.value = true;
      operationError.value = null;
      operationMessage.value = null;

      final operationResult = await _createSubscription.execute(
        billingAccountId: account.id,
        priceId: price.id,
      );
      final result = operationResult.data!;
      if (isClosed ||
          generation != _loadGeneration ||
          selectedAccount.value?.id != account.id ||
          selectedPrice.value?.id != price.id) {
        return;
      }

      purchaseResult.value = result;
      subscriptions.removeWhere((item) => item.id == result.subscription.id);
      subscriptions.insert(0, result.subscription);
      operationMessage.value = operationResult.message;
      trialPreview.value = null;
    } catch (error) {
      if (isClosed) return;
      operationError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر إنشاء الاشتراك.',
      );
    } finally {
      if (!isClosed && generation == _loadGeneration) {
        isPurchasing.value = false;
      }
    }
  }

  Future<void> approveTrialForSubscription(int subscriptionId) async {
    final subscription = _firstOrNull(
      subscriptions,
      (item) => item.id == subscriptionId,
    );
    final redemptionId = subscription?.trialRedemptionId;
    if (redemptionId == null ||
        subscription?.trialRedemptionStatus != BillingTrialRedemptionStatus.pendingApproval ||
        !canApproveTrial ||
        isApprovingTrial.value) {
      return;
    }

    final generation = _loadGeneration;
    try {
      isApprovingTrial.value = true;
      operationError.value = null;
      operationMessage.value = null;

      final approvalResult = await _approveTrial.execute(redemptionId);
      final details = await _getSubscriptionDetails.execute(subscriptionId);
      if (isClosed || generation != _loadGeneration || _networkId == null) {
        return;
      }

      purchaseResult.value = details;
      subscriptions.removeWhere((item) => item.id == subscriptionId);
      subscriptions.insert(0, details.subscription);
      operationMessage.value = approvalResult.message;
    } catch (error) {
      if (isClosed) return;
      operationError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر اعتماد طلب التجربة.',
      );
    } finally {
      if (!isClosed && generation == _loadGeneration) {
        isApprovingTrial.value = false;
      }
    }
  }

  T? _firstOrNull<T>(
    Iterable<T> values,
    bool Function(T value) predicate,
  ) {
    for (final value in values) {
      if (predicate(value)) return value;
    }
    return null;
  }

  void clear() {
    _loadGeneration++;
    _financialRecordsGeneration++;
    _loadedFinancialRecordTypes.clear();
    _networkId = null;
    accounts.clear();
    currencies.clear();
    plans.clear();
    subscriptions.clear();
    financialRecords.clear();
    financialRecordType.value = PlatformBillingRecordType.invoices;
    financialRecordsNextCursor.value = null;
    financialRecordsPreviousCursor.value = null;
    financialRecordsError.value = null;
    isLoadingFinancialRecords.value = false;
    isLoadingMoreFinancialRecords.value = false;
    _financialRecordsCursor = null;
    selectedAccount.value = null;
    selectedAccountId.value = null;
    selectedCurrencyId.value = null;
    selectedPlan.value = null;
    selectedPlanId.value = null;
    selectedPrice.value = null;
    selectedPriceId.value = null;
    trialPreview.value = null;
    purchaseResult.value = null;
    errorMessage.value = null;
    operationError.value = null;
    operationMessage.value = null;
    isLoading.value = false;
    isCreatingAccount.value = false;
    isPreviewing.value = false;
    isPurchasing.value = false;
    isApprovingTrial.value = false;
    hasLoaded.value = false;
  }
}
