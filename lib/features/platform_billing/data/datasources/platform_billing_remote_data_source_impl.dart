import 'package:netsales_dashboard/core/constants/api_constants.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/api_service.dart';
import 'package:netsales_dashboard/features/platform_billing/data/datasources/platform_billing_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_account_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_currency_model.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_plan_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_subscription_purchase_result_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_trial_eligibility_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_subscription_model.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_plan_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_eligibility_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_records_page_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_record_model.dart';

class PlatformBillingRemoteDataSourceImpl
    implements PlatformBillingRemoteDataSource {
  const PlatformBillingRemoteDataSourceImpl();

  @override
  Future<List<PlatformBillingAccountEntity>> getNetworkAccounts(
    int networkId,
  ) async {
    final response = await ApiService.instance
        .getList<PlatformBillingAccountModel>(
          ApiConstants.platformBillingAccounts,
          queryParameters: {'network_id': networkId, 'all': true},
          perPage: 100,
          fromJson: PlatformBillingAccountModel.fromJson,
        );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل حسابات فوترة الشبكة.',
      );
    }

    return response.data!;
  }

  @override
  Future<List<PlatformBillingCurrencyEntity>> getCurrencies() async {
    final response = await ApiService.instance
        .getList<PlatformBillingCurrencyModel>(
          ApiConstants.platformBillingCurrencies,
          queryParameters: const {'all': true},
          perPage: 100,
          fromJson: PlatformBillingCurrencyModel.fromJson,
        );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل العملات المتاحة.',
      );
    }

    return response.data!;
  }

  @override
  Future<List<PlatformBillingPlanEntity>> getPublishedPlans() async {
    final response = await ApiService.instance
        .getList<PlatformBillingPlanModel>(
          ApiConstants.platformBillingPlans,
          queryParameters: const {'is_active': true, 'all': true},
          perPage: 100,
          fromJson: PlatformBillingPlanModel.fromJson,
        );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل خطط الاشتراك المنشورة.',
      );
    }

    return response.data!;
  }

  @override
  Future<List<PlatformSubscriptionEntity>> getNetworkSubscriptions(
    int networkId,
  ) async {
    final response = await ApiService.instance
        .getList<PlatformSubscriptionModel>(
          ApiConstants.platformBillingSubscriptions,
          queryParameters: {'network_id': networkId, 'all': true},
          perPage: 100,
          fromJson: PlatformSubscriptionModel.fromJson,
        );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل اشتراكات الشبكة.',
      );
    }

    return response.data!;
  }

  @override
  Future<PlatformBillingRecordsPageEntity> getNetworkFinancialRecords({
    required int networkId,
    required PlatformBillingRecordType type,
    String? cursor,
    String? search,
    String? status,
  }) async {
    final endpoint = switch (type) {
      PlatformBillingRecordType.invoices => ApiConstants.platformBillingInvoices,
      PlatformBillingRecordType.payments => ApiConstants.platformBillingPayments,
      PlatformBillingRecordType.refunds => ApiConstants.platformBillingRefunds,
    };
    final parser = switch (type) {
      PlatformBillingRecordType.invoices =>
        PlatformBillingRecordModel.fromInvoiceJson,
      PlatformBillingRecordType.payments =>
        PlatformBillingRecordModel.fromPaymentJson,
      PlatformBillingRecordType.refunds =>
        PlatformBillingRecordModel.fromRefundJson,
    };

    final response = await ApiService.instance
        .getList<PlatformBillingRecordModel>(
          endpoint,
          cursor: cursor,
          perPage: 20,
          queryParameters: {
            'network_id': networkId,
            if (search != null && search.trim().isNotEmpty)
              'search': search.trim(),
            if (status != null && status.isNotEmpty) 'status': status,
          },
          fromJson: parser,
        );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل سجل الفواتير والتحصيلات والاستردادات.',
      );
    }

    return PlatformBillingRecordsPageEntity(
      items: response.data!,
      nextCursor: response.nextCursor,
      previousCursor: response.prevCursor,
    );
  }

  @override
  Future<OperationResult<PlatformBillingAccountEntity>> createNetworkAccount({
    required int networkId,
    required int currencyId,
  }) async {
    final response =
        await ApiService.instance.post<PlatformBillingAccountModel>(
      ApiConstants.platformBillingAccounts,
      data: {'network_id': networkId, 'currency_id': currencyId},
      fromJson: PlatformBillingAccountModel.fromJson,
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر إنشاء حساب الفوترة للشبكة.',
      );
    }

    return OperationResult<PlatformBillingAccountEntity>(
      data: response.data!,
      message: response.message,
    );
  }

  @override
  Future<PlatformTrialEligibilityEntity> previewTrialEligibility({
    required int billingAccountId,
    required int priceId,
  }) async {
    final response =
        await ApiService.instance.get<PlatformTrialEligibilityModel>(
      ApiConstants.platformBillingTrialEligibility(billingAccountId, priceId),
      fromJson: PlatformTrialEligibilityModel.fromJson,
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر التحقق من أهلية التجربة وجاهزية الاشتراك.',
      );
    }

    return response.data!;
  }

  @override
  Future<OperationResult<PlatformSubscriptionPurchaseResultEntity>> createSubscription({
    required int billingAccountId,
    required int priceId,
  }) async {
    final response =
        await ApiService.instance.post<PlatformSubscriptionPurchaseResultModel>(
      ApiConstants.platformBillingSubscriptions,
      data: {'billing_account_id': billingAccountId, 'price_id': priceId},
      fromJson: PlatformSubscriptionPurchaseResultModel.fromPurchaseJson,
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر إنشاء الاشتراك.',
      );
    }

    return OperationResult<PlatformSubscriptionPurchaseResultEntity>(
      data: response.data!,
      message: response.message,
    );
  }

  @override
  Future<OperationResult<void>> approveTrialRedemption(int redemptionId) async {
    final response = await ApiService.instance.post<Map<String, dynamic>>(
      ApiConstants.platformTrialRedemptionApprove(redemptionId),
      fromJson: JsonParser.map,
    );

    if (!response.success) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر اعتماد طلب التجربة.',
      );
    }

    return OperationResult<void>(message: response.message);
  }

  @override
  Future<PlatformSubscriptionPurchaseResultEntity> getSubscriptionDetails(
    int subscriptionId,
  ) async {
    final response =
        await ApiService.instance.get<PlatformSubscriptionPurchaseResultModel>(
      ApiConstants.platformBillingSubscription(subscriptionId),
      fromJson: PlatformSubscriptionPurchaseResultModel.fromDetailsJson,
    );

    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'تعذر تحميل تفاصيل الاشتراك.',
      );
    }

    return response.data!;
  }
}
