import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/data/datasources/platform_billing_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_billing/data/datasources/platform_billing_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_billing/data/repositories/platform_billing_repository_impl.dart';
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

class PlatformBillingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlatformBillingRemoteDataSource>(
      () => const PlatformBillingRemoteDataSourceImpl(),
    );
    Get.lazyPut<PlatformBillingRepository>(
      () => PlatformBillingRepositoryImpl(Get.find()),
    );
    Get.lazyPut(() => GetNetworkBillingAccountsUseCase(Get.find()));
    Get.lazyPut(() => GetPlatformBillingCurrenciesUseCase(Get.find()));
    Get.lazyPut(() => GetPublishedBillingPlansUseCase(Get.find()));
    Get.lazyPut(() => GetNetworkSubscriptionsUseCase(Get.find()));
    Get.lazyPut(() => GetNetworkFinancialRecordsUseCase(Get.find()));
    Get.lazyPut(() => CreateNetworkBillingAccountUseCase(Get.find()));
    Get.lazyPut(() => PreviewPlatformTrialEligibilityUseCase(Get.find()));
    Get.lazyPut(() => CreatePlatformSubscriptionUseCase(Get.find()));
    Get.lazyPut(() => ApprovePlatformTrialRedemptionUseCase(Get.find()));
    Get.lazyPut(() => GetPlatformSubscriptionDetailsUseCase(Get.find()));
    Get.lazyPut(
      () => PlatformNetworkCommercialController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
    );
  }
}
