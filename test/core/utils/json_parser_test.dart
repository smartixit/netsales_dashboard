import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/enums/billing_interval.dart';
import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';

void main() {
  group('JsonParser', () {
    test('normalizes Arabic and Persian digits through NumberParser', () {
      expect(JsonParser.intValue('١٢٣٤'), 1234);
      expect(JsonParser.intValue('۱۲۳۴'), 1234);
      expect(JsonParser.doubleValue('١٢٣٫٥'), 123.5);
      expect(JsonParser.intValue('١٬٢٣٤'), 1234);
      expect(JsonParser.doubleValue('١٢٣.٥'), 123.5);
    });

    test('preserves null semantics and safely handles malformed collections', () {
      expect(JsonParser.nullableString('   '), isNull);
      expect(JsonParser.nullableInt('not-a-number'), isNull);
      expect(JsonParser.map(null), isEmpty);
      expect(JsonParser.list(null), isEmpty);
      expect(JsonParser.listOf('not-a-list', (value) => value), isEmpty);
    });

    test('accepts explicit boolean wire values without guessing unknown values', () {
      expect(JsonParser.boolean('yes'), isTrue);
      expect(JsonParser.boolean('off'), isFalse);
      expect(JsonParser.boolean('unexpected'), isFalse);
      expect(JsonParser.boolean('unexpected', true), isTrue);
    });

    test('parses timestamps and keeps unknown enum values explicit', () {
      expect(
        JsonParser.dateTime('2026-12-01T10:00:00+03:00'),
        isA<DateTime>(),
      );
      expect(BillingStatus.fromWire('ACTIVE'), BillingStatus.active);
      expect(BillingStatus.fromWire('FUTURE_STATUS'), BillingStatus.unknown);
      expect(BillingInterval.fromWire('MONTH'), BillingInterval.month);
      expect(BillingInterval.fromWire('FORTNIGHT'), BillingInterval.unknown);
    });
  });
}
