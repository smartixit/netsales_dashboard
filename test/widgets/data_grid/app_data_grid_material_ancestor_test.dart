import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_column.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_state.dart';

void main() {
  testWidgets(
    'provides a Material ancestor for the shared search field',
    (tester) async {
      final searchController = TextEditingController();
      addTearDown(searchController.dispose);

      final source = NetSalesDataGridSource<String>(
        items: const [],
        columns: [
          AppDataGridColumn<String>(
            name: 'name',
            label: 'الاسم',
            valueGetter: (item) => item,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            height: 520,
            child: AppDataGrid<String>(
              source: source,
              viewState: AppDataGridViewState.empty,
              searchController: searchController,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(TextFormField), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(TextFormField),
          matching: find.byType(Material),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
