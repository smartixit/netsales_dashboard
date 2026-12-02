import 'package:netsales_dashboard/core/enums/billing_purchase_blocker.dart';
import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_eligibility_reason.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_policy_entity.dart';

class PlatformTrialEligibilityEntity {
  const PlatformTrialEligibilityEntity({
    required this.billingAccountId,
    required this.networkId,
    required this.networkName,
    required this.planId,
    required this.planVersionId,
    required this.planName,
    required this.priceId,
    required this.unitAmountMinor,
    required this.setupFeeMinor,
    required this.currencyCode,
    required this.currencySymbol,
    required this.decimalPlaces,
    required this.trialEligible,
    required this.trialReasonCode,
    required this.trialPolicy,
    required this.dunningReady,
    required this.purchaseReady,
    required this.purchaseBlockers,
    required this.existingSubscriptionId,
    required this.existingSubscriptionStatus,
  });

  final int billingAccountId;
  final int networkId;
  final String networkName;
  final int planId;
  final int planVersionId;
  final String planName;
  final int priceId;
  final int unitAmountMinor;
  final int setupFeeMinor;
  final String currencyCode;
  final String currencySymbol;
  final int decimalPlaces;
  final bool trialEligible;
  final BillingTrialEligibilityReason? trialReasonCode;
  final PlatformTrialPolicyEntity? trialPolicy;
  final bool dunningReady;
  final bool purchaseReady;
  final List<BillingPurchaseBlocker> purchaseBlockers;
  final int? existingSubscriptionId;
  final BillingStatus? existingSubscriptionStatus;
}
