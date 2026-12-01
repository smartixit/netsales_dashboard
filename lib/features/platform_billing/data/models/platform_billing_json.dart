class PlatformBillingJson {
  const PlatformBillingJson._();

  static Map<String, dynamic> map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const <String, dynamic>{};
  }

  static List<dynamic> list(dynamic value) =>
      value is List ? value : const <dynamic>[];

  static int integer(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static int? nullableInteger(dynamic value) {
    if (value == null) return null;
    return integer(value);
  }

  static String string(dynamic value, [String fallback = '']) =>
      value?.toString() ?? fallback;

  static String? nullableString(dynamic value) {
    if (value == null) return null;
    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }

  static bool boolean(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return value?.toString() == '1' || value?.toString().toLowerCase() == 'true';
  }
}
