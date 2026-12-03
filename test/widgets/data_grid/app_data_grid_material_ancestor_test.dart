import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/themes/app_themes.dart';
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
        ScreenUtilInit(
          designSize: const Size(1440, 900),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            home: SizedBox(
              height: 520,
              child: AppDataGrid<String>(
                source: source,
                viewState: AppDataGridViewState.empty,
                searchController: searchController,
              ),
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

  testWidgets(
    'rebuilds the Syncfusion grid immediately after column resize commits',
    (tester) async {
      final source = NetSalesDataGridSource<String>(
        items: const ['Network'],
        columns: [
          AppDataGridColumn<String>(
            name: 'name',
            label: 'Name',
            valueGetter: (item) => item,
            width: 180,
          ),
        ],
      );
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 900),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            theme: AppThemes.light,
            home: Scaffold(
              body: AppDataGrid<String>(source: source),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('data-grid-desktop-0')),
        findsOneWidget,
      );

      source
        ..updateColumnWidth('name', 260)
        ..commitColumnLayout();
      await tester.pump();

      expect(
        find.byKey(const ValueKey('data-grid-desktop-1')),
        findsOneWidget,
      );
      expect(source.columns.single.width, 260);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      source.disposeColumnLayoutNotifier();
    },
  );
}
