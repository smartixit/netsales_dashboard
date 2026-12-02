import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/enums/billing_interval.dart';
import 'package:netsales_dashboard/core/enums/billing_plan_version_status.dart';
import 'package:netsales_dashboard/core/enums/billing_purchase_blocker.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_eligibility_reason.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_start_trigger.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_eligibility_mode.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_scope.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/presentation/enums/semantic_tone.dart';

void main() {
  group('EnumPresentationRegistry billing trial states', () {
    test('presents trial redemption lifecycle statuses centrally', () {
      final expired = EnumPresentationRegistry.resolveBillingTrialRedemptionStatus(
        BillingTrialRedemptionStatus.expired,
      );

      expect(expired.label, 'منتهية');
      expect(expired.tone, SemanticTone.neutral);
      expect(expired.isKnown, isTrue);
    });

    test('presents eligibility mode and redemption scope centrally', () {
      final eligibility = EnumPresentationRegistry.resolveBillingTrialEligibilityMode(
        BillingTrialEligibilityMode.newNetwork,
      );
      final scope = EnumPresentationRegistry.resolveBillingTrialRedemptionScope(
        BillingTrialRedemptionScope.network,
      );

      expect(eligibility.label, 'الشبكات التي لم تشترك من قبل');
      expect(scope.label, 'مرة واحدة للشبكة');
      expect(eligibility.isKnown, isTrue);
      expect(scope.isKnown, isTrue);
    });


    test('routes every new billing enum through its presentation resolver', () {
      final planStatus = EnumPresentationRegistry.resolveBillingPlanVersionStatus(
        BillingPlanVersionStatus.published,
      );
      final interval = EnumPresentationRegistry.resolveBillingInterval(
        BillingInterval.month,
      );
      final duration = EnumPresentationRegistry.resolveBillingTrialDurationUnit(
        BillingTrialDurationUnit.day,
      );
      final trigger = EnumPresentationRegistry.resolveBillingTrialStartTrigger(
        BillingTrialStartTrigger.firstActivation,
      );
      final endBehavior = EnumPresentationRegistry.resolveBillingTrialEndBehavior(
        BillingTrialEndBehavior.createInvoice,
      );
      final unavailable = EnumPresentationRegistry.resolveBillingTrialEligibilityReason(
        BillingTrialEligibilityReason.notAvailable,
      );
      final alreadyRedeemed = EnumPresentationRegistry.resolveBillingTrialEligibilityReason(
        BillingTrialEligibilityReason.alreadyRedeemed,
      );
      final blocker = EnumPresentationRegistry.resolveBillingPurchaseBlocker(
        BillingPurchaseBlocker.networkSubscriptionAlreadyExists,
      );

      expect(planStatus.label, BillingPlanVersionStatus.published.label);
      expect(planStatus.tone, SemanticTone.success);
      expect(interval.label, BillingInterval.month.label);
      expect(interval.isKnown, isTrue);
      expect(duration.label, BillingTrialDurationUnit.day.label);
      expect(duration.isKnown, isTrue);
      expect(trigger.label, BillingTrialStartTrigger.firstActivation.label);
      expect(trigger.isKnown, isTrue);
      expect(endBehavior.label, BillingTrialEndBehavior.createInvoice.label);
      expect(endBehavior.isKnown, isTrue);
      expect(unavailable.tone, SemanticTone.warning);
      expect(unavailable.isKnown, isTrue);
      expect(alreadyRedeemed.isKnown, isTrue);
      expect(blocker.label, BillingPurchaseBlocker.networkSubscriptionAlreadyExists.label);
      expect(blocker.tone, SemanticTone.warning);
      expect(blocker.isKnown, isTrue);
    });

    test('uses unknown-safe presentations for every billing resolver', () {
      final presentations = [
        EnumPresentationRegistry.resolveBillingPlanVersionStatus(
          BillingPlanVersionStatus.unknown,
        ),
        EnumPresentationRegistry.resolveBillingInterval(BillingInterval.unknown),
        EnumPresentationRegistry.resolveBillingTrialDurationUnit(
          BillingTrialDurationUnit.unknown,
        ),
        EnumPresentationRegistry.resolveBillingTrialStartTrigger(
          BillingTrialStartTrigger.unknown,
        ),
        EnumPresentationRegistry.resolveBillingTrialEndBehavior(
          BillingTrialEndBehavior.unknown,
        ),
        EnumPresentationRegistry.resolveBillingTrialEligibilityReason(
          BillingTrialEligibilityReason.unknown,
        ),
        EnumPresentationRegistry.resolveBillingPurchaseBlocker(
          BillingPurchaseBlocker.unknown,
        ),
      ];

      expect(presentations.every((item) => !item.isKnown), isTrue);
    });

    test('maps every billing wire value and renders every state centrally', () {
      for (final value in BillingPlanVersionStatus.values) {
        expect(BillingPlanVersionStatus.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingPlanVersionStatus(value);
        expect(view.label, value.label);
        expect(view.tone, value.tone);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingInterval.values) {
        expect(BillingInterval.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingInterval(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingTrialDurationUnit.values) {
        expect(BillingTrialDurationUnit.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingTrialDurationUnit(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingTrialStartTrigger.values) {
        expect(BillingTrialStartTrigger.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingTrialStartTrigger(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingTrialEndBehavior.values) {
        expect(BillingTrialEndBehavior.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingTrialEndBehavior(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingTrialEligibilityReason.values) {
        expect(BillingTrialEligibilityReason.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingTrialEligibilityReason(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingPurchaseBlocker.values) {
        expect(BillingPurchaseBlocker.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingPurchaseBlocker(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingTrialRedemptionStatus.values) {
        expect(BillingTrialRedemptionStatus.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingTrialRedemptionStatus(value);
        expect(view.label, value.label);
        expect(view.tone, value.tone);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingTrialEligibilityMode.values) {
        expect(BillingTrialEligibilityMode.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingTrialEligibilityMode(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }

      for (final value in BillingTrialRedemptionScope.values) {
        expect(BillingTrialRedemptionScope.fromWire(value.wireValue), value);
        final view = EnumPresentationRegistry.resolveBillingTrialRedemptionScope(value);
        expect(view.label, value.label);
        expect(view.isKnown, value.isKnown);
      }
    });

    test('keeps unknown wire states visible as unknown', () {
      final eligibility = EnumPresentationRegistry.resolveBillingTrialEligibilityMode(
        BillingTrialEligibilityMode.unknown,
      );
      final scope = EnumPresentationRegistry.resolveBillingTrialRedemptionScope(
        BillingTrialRedemptionScope.unknown,
      );
      final status = EnumPresentationRegistry.resolveBillingTrialRedemptionStatus(
        BillingTrialRedemptionStatus.unknown,
      );

      expect(eligibility.isKnown, isFalse);
      expect(scope.isKnown, isFalse);
      expect(status.isKnown, isFalse);
    });
  });
}
