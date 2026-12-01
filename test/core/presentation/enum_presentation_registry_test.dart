import 'package:flutter_test/flutter_test.dart';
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
