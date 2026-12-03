import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

abstract final class PlatformNetworkGridQueryMapper {
  static List<PlatformNetworkGridFilter> replaceColumnFilters({
    required List<PlatformNetworkGridFilter> current,
    required DataGridFilterChangeDetails details,
  }) {
    final field = details.column.columnName;
    if (field == 'actions') return List.of(current);

    final result = current.where((filter) => filter.field != field).toList();
    for (final condition in details.filterConditions) {
      final operator = _operatorFor(condition.type);
      if (operator == null) continue;
      result.add(
        PlatformNetworkGridFilter(
          field: field,
          operator: operator,
          value: _valueFor(field, condition.value),
          logic: condition.filterOperator.name,
        ),
      );
    }
    return result;
  }

  static List<PlatformNetworkGridSort> updateSorts({
    required List<PlatformNetworkGridSort> current,
    required SortColumnDetails? next,
    required SortColumnDetails? previous,
  }) {
    final result = List<PlatformNetworkGridSort>.of(current);
    if (previous != null) {
      result.removeWhere((sort) => sort.field == previous.name);
    }
    if (next != null) {
      result.removeWhere((sort) => sort.field == next.name);
      result.add(
        PlatformNetworkGridSort(
          field: next.name,
          direction: next.sortDirection == DataGridSortDirection.ascending
              ? 'asc'
              : 'desc',
        ),
      );
    }
    return result;
  }

  static String? _operatorFor(FilterType type) => switch (type) {
    FilterType.contains => 'contains',
    FilterType.doesNotContain => 'not_contains',
    FilterType.beginsWith => 'starts_with',
    FilterType.doesNotBeginWith => 'not_starts_with',
    FilterType.endsWith => 'ends_with',
    FilterType.doesNotEndsWith => 'not_ends_with',
    FilterType.equals => 'equals',
    FilterType.notEqual => 'not_equals',
    FilterType.lessThan => 'less_than',
    FilterType.lessThanOrEqual => 'less_than_or_equal',
    FilterType.greaterThan => 'greater_than',
    FilterType.greaterThanOrEqual => 'greater_than_or_equal',
  };

  static String _valueFor(String field, Object? value) {
    if (field == 'status' && value is String) {
      for (final status in NetworkStatus.values.where((item) => item.isKnown)) {
        if (status.label == value) return status.wireValue;
      }
    }
    if (value is DateTime) {
      final year = value.year.toString().padLeft(4, '0');
      final month = value.month.toString().padLeft(2, '0');
      final day = value.day.toString().padLeft(2, '0');
      return '$year-$month-$day';
    }
    return value?.toString() ?? '';
  }
}
