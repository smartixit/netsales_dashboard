import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/adapters/platform_network_directory_grid_source.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/adapters/platform_network_review_grid_source.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_grid_features.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_column.dart';

class _GridRecord {
  const _GridRecord(this.name);

  final String name;
}

void main() {
  group('Platform network data-grid configuration', () {
    test('directory business columns support sorting and filtering', () {
      final source = PlatformNetworkDirectoryGridSource();
      final businessColumns =
          source.columns.where((column) => column.name != 'actions');

      expect(businessColumns, isNotEmpty);
      expect(businessColumns.every((column) => column.allowSorting), isTrue);
      expect(businessColumns.every((column) => column.allowFiltering), isTrue);
      expect(
        source.columns.singleWhere((column) => column.name == 'actions')
            .allowSorting,
        isFalse,
      );
      expect(
        source.columns.singleWhere((column) => column.name == 'actions')
            .allowFiltering,
        isFalse,
      );
      source.disposeColumnLayoutNotifier();
    });

    test('review queue columns support sorting and filtering', () {
      final source = PlatformNetworkReviewGridSource();

      expect(source.columns, isNotEmpty);
      expect(source.columns.every((column) => column.allowSorting), isTrue);
      expect(source.columns.every((column) => column.allowFiltering), isTrue);

      source.disposeColumnLayoutNotifier();
    });
  });

  test('both platform network grids expose sort and filter icons on hover', () {
    for (final features in [
      platformNetworkDirectoryGridFeatures,
      platformNetworkReviewGridFeatures,
    ]) {
      expect(features.allowSorting, isTrue);
      expect(features.allowMultiColumnSorting, isTrue);
      expect(features.allowFiltering, isTrue);
      expect(features.showColumnHeaderIconOnHover, isTrue);
      expect(features.allowColumnResizing, isTrue);
      expect(features.allowColumnDragging, isTrue);
      expect(features.showSortNumbers, isTrue);
    }
  });

  group('NetSalesDataGridSource column resizing', () {
    late NetSalesDataGridSource<_GridRecord> source;

    setUp(() {
      source = NetSalesDataGridSource<_GridRecord>(
        items: const [_GridRecord('Network')],
        columns: const [
          AppDataGridColumn<_GridRecord>(
            name: 'name',
            label: 'Name',
            valueGetter: _readName,
            width: 160,
          ),
        ],
      );
    });

    tearDown(() {
      source.disposeColumnLayoutNotifier();
    });

    test('persists the resized width in its column definition', () {
      source.updateColumnWidth('name', 280);

      expect(source.columns.single.width, 280);
    });

    test('notifies the grid host after a resize gesture is committed', () {
      var notifications = 0;
      source.columnLayoutVersion.addListener(() => notifications++);

      source.updateColumnWidth('name', 240);
      expect(notifications, 0);

      source.commitColumnLayout();

      expect(source.columnLayoutVersion.value, 1);
      expect(notifications, 1);
    });
  });
}

Object? _readName(_GridRecord record) => record.name;
