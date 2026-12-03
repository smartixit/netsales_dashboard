import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/themes/app_themes.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/adapters/platform_network_directory_grid_source.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_action_menus.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';

void main() {
  testWidgets(
    'opens the direct-management menu and executes the selected open action',
    (tester) async {
      var opened = false;
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 900),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            theme: AppThemes.light,
            home: Scaffold(
              body: Center(
                child: PlatformNetworkRowActionsMenu(
                  onOpen: () => opened = true,
                  canEdit: false,
                  canDelete: false,
                  canRestore: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('إدارة الشبكة'));
      await tester.pumpAndSettle();

      expect(find.text('فتح ملف الشبكة'), findsOneWidget);

      await tester.tap(find.text('فتح ملف الشبكة'));
      await tester.pumpAndSettle();

      expect(opened, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'opens direct-management actions from the rendered network directory grid',
    (tester) async {
      var opened = false;
      final source = PlatformNetworkDirectoryGridSource()
        ..configureActions(
          onOpen: null,
          onStatus: null,
          onEdit: null,
          onDelete: null,
          onRestore: null,
          trashView: false,
        )
        ..replaceRows([
          const PlatformNetworkDirectoryEntity(
            id: 901,
            name: 'شبكة الاختبار',
            networkUuid: 'network-901',
            status: 'ACTIVE',
            statusLabel: 'نشطة',
            holderName: 'المالك',
            phoneNumber: '777000000',
            email: null,
            address: null,
            governorate: null,
            directorate: null,
            createdAt: '2026-12-03',
            logoUrl: null,
          ),
        ]);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 900),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            theme: AppThemes.light,
            home: Scaffold(
              body: SizedBox(
                width: 1440,
                height: 520,
                child: AppDataGrid<PlatformNetworkDirectoryEntity>(
                  source: source,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final trigger = find.byTooltip('إدارة الشبكة');
      final statusTrigger = find.byTooltip('تغيير الحالة');
      expect(trigger, findsNothing);
      expect(statusTrigger, findsNothing);

      source.configureActions(
        onOpen: (_) => opened = true,
        onStatus: (_, _, _) {},
        onEdit: (_) async {},
        onDelete: (_) async {},
        onRestore: null,
        trashView: false,
      );
      await tester.pumpAndSettle();

      expect(trigger, findsOneWidget);
      expect(statusTrigger, findsOneWidget);

      await tester.tap(trigger);
      await tester.pumpAndSettle();

      expect(find.text('فتح ملف الشبكة'), findsOneWidget);
      expect(find.text('تعديل بيانات الشبكة'), findsOneWidget);
      expect(find.text('نقل إلى سلة المحذوفات'), findsOneWidget);
      await tester.tap(find.text('فتح ملف الشبكة'));
      await tester.pumpAndSettle();

      expect(opened, isTrue);

      await tester.tap(statusTrigger);
      await tester.pumpAndSettle();

      expect(find.text('إيقاف الشبكة مؤقتاً'), findsOneWidget);
      expect(find.text('حظر الشبكة'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      source.disposeColumnLayoutNotifier();
    },
  );

  testWidgets(
    'shows the restore action inside each network identity in the recycle bin',
    (tester) async {
      final source = PlatformNetworkDirectoryGridSource()
        ..configureActions(
          onOpen: null,
          onStatus: null,
          onEdit: null,
          onDelete: null,
          onRestore: (_) async {},
          trashView: true,
        )
        ..replaceRows([
          const PlatformNetworkDirectoryEntity(
            id: 902,
            name: 'شبكة محذوفة',
            networkUuid: 'network-902',
            status: 'INACTIVE',
            statusLabel: 'غير نشطة',
            holderName: 'المالك',
            phoneNumber: '777000001',
            email: null,
            address: null,
            governorate: null,
            directorate: null,
            createdAt: '2026-12-03',
            logoUrl: null,
          ),
        ]);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 900),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            theme: AppThemes.light,
            home: Scaffold(
              body: SizedBox(
                width: 1440,
                height: 520,
                child: AppDataGrid<PlatformNetworkDirectoryEntity>(
                  source: source,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('إدارة الشبكة'));
      await tester.pumpAndSettle();

      expect(find.text('استعادة الشبكة'), findsOneWidget);
      expect(find.text('فتح ملف الشبكة'), findsNothing);
      expect(find.byTooltip('تغيير الحالة'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      source.disposeColumnLayoutNotifier();
    },
  );

  testWidgets(
    'hides the direct-management menu when no authorized action is available',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 900),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            theme: AppThemes.light,
            home: const Scaffold(
              body: Center(
                child: PlatformNetworkRowActionsMenu(
                  canEdit: false,
                  canDelete: false,
                  canRestore: false,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byTooltip('إدارة الشبكة'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
