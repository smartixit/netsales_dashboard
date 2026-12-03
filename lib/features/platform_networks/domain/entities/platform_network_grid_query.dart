class PlatformNetworkGridFilter {
  const PlatformNetworkGridFilter({
    required this.field,
    required this.operator,
    required this.value,
    this.logic = 'or',
  });

  final String field;
  final String operator;
  final String value;
  final String logic;

  Map<String, String> toQueryMap() => {
    'field': field,
    'operator': operator,
    'value': value,
    'logic': logic,
  };
}

class PlatformNetworkGridSort {
  const PlatformNetworkGridSort({
    required this.field,
    required this.direction,
  });

  final String field;
  final String direction;

  Map<String, String> toQueryMap() => {
    'field': field,
    'direction': direction,
  };
}
