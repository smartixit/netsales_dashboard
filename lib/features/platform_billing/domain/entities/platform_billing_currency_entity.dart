class PlatformBillingCurrencyEntity {
  const PlatformBillingCurrencyEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.nativeName,
    required this.symbol,
    required this.decimalPlaces,
    required this.isActive,
  });

  final int id;
  final String code;
  final String name;
  final String? nativeName;
  final String symbol;
  final int decimalPlaces;
  final bool isActive;
}
