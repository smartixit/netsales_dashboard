import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';

void main() {
  group('PlatformDashboardDateFormatter', () {
    test('formats the Asia/Aden wall-clock time without shifting its offset', () {
      expect(
        PlatformDashboardDateFormatter.format('2026-12-01T17:45:00+03:00'),
        '01/12/2026 17:45',
      );
    });

    test('formats date-only chart labels for compact axis and insight views', () {
      expect(
        PlatformDashboardDateFormatter.format('2026-11-30'),
        '30/11/2026',
      );
    });

    test('returns the fallback for null or blank values', () {
      expect(PlatformDashboardDateFormatter.format(null), '—');
      expect(PlatformDashboardDateFormatter.format('  '), '—');
    });

    test('preserves non-ISO values rather than inventing a date', () {
      expect(
        PlatformDashboardDateFormatter.format('date unavailable'),
        'date unavailable',
      );
    });
  });
}
