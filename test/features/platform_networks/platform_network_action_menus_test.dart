import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/themes/app_themes.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_action_menus.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';

void main() {
  testWidgets(
    'opens the direct-management menu and executes the selected open action',
    (tester) async {
      var opened = false;
      final network = PlatformNetworkDirectoryEntity(
        id: 41,
        name: 'شبكة الاختبار',
        networkUuid: 'network-test-41',
        status: 'ACTIVE',
        statusLabel: 'نشطة',
        holderName: 'مالك الشبكة',
        phoneNumber: '777000111',
        governorateName: 'صنعاء',
        directorateName: 'السبعين',
        logoUrl: null,
        createdAt: '2026-12-03',
      );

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
