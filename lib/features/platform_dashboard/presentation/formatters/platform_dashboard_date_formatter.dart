/// Formats ISO-8601 values returned by the platform API without changing
/// their wall-clock time. The overview timestamps are generated in Asia/Aden.
abstract final class PlatformDashboardDateFormatter {
  PlatformDashboardDateFormatter._();

  static final RegExp _isoDateTime = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2})',
  );
  static final RegExp _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static String format(String? value, {String fallback = '—'}) {
    if (value == null || value.trim().isEmpty) return fallback;

    final dateTimeMatch = _isoDateTime.firstMatch(value);
    if (dateTimeMatch != null) {
      final year = dateTimeMatch.group(1)!;
      final month = dateTimeMatch.group(2)!;
      final day = dateTimeMatch.group(3)!;
      final hour = dateTimeMatch.group(4)!;
      final minute = dateTimeMatch.group(5)!;
      return day + '/' + month + '/' + year + ' ' + hour + ':' + minute;
    }

    final dateMatch = _isoDate.firstMatch(value);
    if (dateMatch != null) {
      return dateMatch.group(3)! +
          '/' +
          dateMatch.group(2)! +
          '/' +
          dateMatch.group(1)!;
    }

    return value;
  }
}
