import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_account_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_plan_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_subscription_purchase_result_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_trial_eligibility_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_subscription_model.dart';

void main() {
  group('Platform billing resource models', () {
    test('maps account network and default currency relationships', () {
      final account = PlatformBillingAccountModel.fromJson({
        'billing_account_id': 71,
        'account_number': 'BILL-00000071-YER',
        'network': {
          'network_id': 14,
          'network_name': 'شبكة الاختبار',
        },
        'default_currency': {
          'currency_id': 1,
          'code': 'YER',
          'name': 'Yemeni Rial',
          'native_name': 'ريال يمني',
          'symbol': 'ر.ي',
          'decimal_places': 2,
          'is_active': true,
        },
        'status': 'ACTIVE',
      });

      expect(account.id, 71);
      expect(account.networkId, 14);
      expect(account.networkName, 'شبكة الاختبار');
      expect(account.currency?.code, 'YER');
      expect(account.currency?.decimalPlaces, 2);
    });

    test('maps only published plan version prices and their currency data', () {
      final plan = PlatformBillingPlanModel.fromJson({
        'plan_id': 5,
        'plan_key': 'starter',
        'name': 'Starter',
        'is_active': true,
        'current_version': {
          'plan_version_id': 51,
          'version_number': 3,
          'status': 'PUBLISHED',
          'prices': [
            {
              'price_id': 501,
              'unit_amount': '1,250.00',
              'setup_fee': '0.00',
              'billing_interval': 'MONTH',
              'billing_interval_label': 'شهري',
              'interval_count': 1,
              'is_active': true,
              'currency': {
                'currency_id': 1,
                'code': 'YER',
                'name': 'Yemeni Rial',
                'symbol': 'ر.ي',
                'decimal_places': 2,
                'is_active': true,
              },
            },
          ],
          'features': [
            {'name': 'عدد نقاط البيع'},
          ],
        },
      });

      expect(plan.id, 5);
      expect(plan.versionId, 51);
      expect(plan.versionStatus, 'PUBLISHED');
      expect(plan.prices.single.unitAmount, '1,250.00');
      expect(plan.prices.single.currency?.code, 'YER');
      expect(plan.features, contains('عدد نقاط البيع'));
    });

    test('maps policy-driven trial preview without calculating money', () {
      final preview = PlatformTrialEligibilityModel.fromJson({
        'billing_account_id': 71,
        'network': {
          'network_id': 14,
          'network_name': 'شبكة الاختبار',
        },
        'plan': {
          'plan_id': 5,
          'plan_version_id': 51,
          'name': 'Starter',
        },
        'price': {
          'price_id': 501,
          'unit_amount_minor': 125000,
          'setup_fee_minor': 0,
        },
        'currency': {
          'code': 'YER',
          'symbol': 'ر.ي',
          'decimal_places': 2,
        },
        'trial': {
          'eligible': true,
          'reason_code': null,
          'policy': {
            'version_number': 2,
            'duration_value': 14,
            'duration_unit': 'DAY',
            'start_trigger': 'FIRST_ACTIVATION',
            'requires_manual_approval': true,
            'end_behavior': 'CREATE_INVOICE',
            'entitlement_mode': 'FULL',
          },
        },
        'dunning': {'ready': true},
        'purchase_ready': true,
        'purchase_blockers': [],
        'existing_subscription': null,
      });

      expect(preview.trialEligible, isTrue);
      expect(preview.purchaseReady, isTrue);
      expect(preview.unitAmountMinor, 125000);
      expect(preview.currencyCode, 'YER');
      expect(preview.trialPolicy?.durationValue, 14);
      expect(preview.trialPolicy?.startTrigger, 'FIRST_ACTIVATION');
      expect(preview.trialPolicy?.requiresManualApproval, isTrue);
    });

    test('maps pending trial redemption and invoice result independently', () {
      final result = PlatformSubscriptionPurchaseResultModel.fromPurchaseJson({
        'subscription': {
          'billing_subscription_id': 901,
          'status': 'INCOMPLETE',
          'status_label': 'غير مكتمل',
          'plan': {'name': 'Starter'},
          'currency': {'code': 'YER'},
          'trial_redemption': {
            'trial_redemption_id': 7001,
            'status': 'PENDING_APPROVAL',
            'policy_version': {
              'duration_value': 14,
              'duration_unit': 'DAY',
              'start_trigger': 'FIRST_ACTIVATION',
              'requires_manual_approval': true,
              'end_behavior': 'CREATE_INVOICE',
            },
          },
        },
        'invoice': null,
      });

      expect(result.subscription.id, 901);
      expect(result.subscription.status, 'INCOMPLETE');
      expect(result.subscription.trialRedemptionId, 7001);
      expect(result.subscription.trialRedemptionStatus, 'PENDING_APPROVAL');
      expect(result.subscription.trialStartTrigger, 'FIRST_ACTIVATION');
      expect(result.invoice, isNull);
    });

    test('maps existing subscriptions and trial lifecycle from read resources', () {
      final subscription = PlatformSubscriptionModel.fromJson({
        'billing_subscription_id': 902,
        'status': 'TRIALING',
        'status_label': 'تجريبي',
        'plan': {'name': 'Starter'},
        'currency': {'code': 'YER'},
        'trial_start_at': '2026-12-01T10:00:00+03:00',
        'trial_end_at': '2026-12-15T10:00:00+03:00',
        'current_period_end': '2027-01-01T00:00:00+03:00',
        'trial_redemption': {
          'trial_redemption_id': 7002,
          'status': 'ACTIVE',
          'policy_version': {
            'duration_value': 14,
            'duration_unit': 'DAY',
            'start_trigger': 'PURCHASE',
            'requires_manual_approval': false,
            'end_behavior': 'CREATE_INVOICE',
          },
        },
      });

      expect(subscription.trialRedemptionStatus, 'ACTIVE');
      expect(subscription.trialStart, '2026-12-01T10:00:00+03:00');
      expect(subscription.trialEnd, '2026-12-15T10:00:00+03:00');
    });
  });
}
