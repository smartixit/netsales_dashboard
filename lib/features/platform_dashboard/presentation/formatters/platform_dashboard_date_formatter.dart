/// Formats ISO-8601 values returned by the platform API without changing
/// their wall-clock time. The overview timestamps are generated in Asia/Aden.
abstract final class PlatformDashboardDateFormatter {
  PlatformDashboardDateFormatter._();

  static final RegExp _isoDateTime = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2})',
  );

  static final RegExp _isoDate = RegExp(r'^(\\d{4})-(\\d{2})-(\\d{2})
    if (value == null || value.trim().isEmpty) return fallback;

    final match = _isoDateTime.firstMatch(value);
    if (match == null) return value;

    final year = match.group(1)!;
    final month = match.group(2)!;
    final day = match.group(3)!;
    final hour = match.group(4)!;
    final minute = match.group(5)!;

    return '$day/$month/$year $hour:$minute';
  }
}
);

  static String format(String? value, {String fallback = '—'}) {
    if (value == null || value.trim().isEmpty) return fallback;

    final match = _isoDateTime.firstMatch(value);
    if (match == null) return value;

    final year = match.group(1)!;
    final month = match.group(2)!;
    final day = match.group(3)!;
    final hour = match.group(4)!;
    final minute = match.group(5)!;

    return '$day/$month/$year $hour:$minute';
  }
}
