import 'package:netsales_dashboard/core/utils/number_parser.dart';

/// Shared, tolerant JSON value parser used by data-layer models.
///
/// Parsing defaults are deliberately explicit: absent optional values remain
/// null, while required values use caller-provided defaults. Enum parsing never
/// fabricates a valid state for unknown wire values.
abstract final class JsonParser {
  JsonParser._();

  static Map<String, dynamic> map(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const <String, dynamic>{};
  }

  static List<Object?> list(Object? value) =>
      value is List ? List<Object?>.from(value) : const <Object?>[];

  static String string(Object? value, [String fallback = '']) =>
      value?.toString() ?? fallback;

  static String? nullableString(Object? value) {
    if (value == null) return null;
    final normalized = value.toString().trim();
    return normalized.isEmpty ? null : normalized;
  }

  static int intValue(Object? value, [int fallback = 0]) =>
      NumberParser.toInt(value) ?? fallback;

  static int? nullableInt(Object? value) => NumberParser.toInt(value);

  static double doubleValue(Object? value, [double fallback = 0]) =>
      NumberParser.toDouble(value) ?? fallback;

  static double? nullableDouble(Object? value) => NumberParser.toDouble(value);

  static num? nullableNumber(Object? value) => NumberParser.toNum(value);

  static bool boolean(Object? value, [bool fallback = false]) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final normalized = value?.toString().trim().toLowerCase();
    return switch (normalized) {
      '1' || 'true' || 'yes' || 'on' => true,
      '0' || 'false' || 'no' || 'off' => false,
      _ => fallback,
    };
  }

  static DateTime? dateTime(Object? value) {
    if (value is DateTime) return value;
    final normalized = nullableString(value);
    return normalized == null ? null : DateTime.tryParse(normalized);
  }

  static T enumValue<T>({
    required Object? value,
    required Iterable<T> values,
    required String Function(T value) wireValue,
    required T unknown,
  }) {
    final normalized = nullableString(value);
    if (normalized == null) return unknown;

    for (final candidate in values) {
      if (wireValue(candidate) == normalized) return candidate;
    }

    return unknown;
  }

  static List<T> listOf<T>(
    Object? value,
    T Function(Object? value) parser,
  ) => list(value).map(parser).toList(growable: false);
}
