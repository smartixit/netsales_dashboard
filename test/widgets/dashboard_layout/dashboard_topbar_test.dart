import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/forui_themes.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/dashboard_layout.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/src/widgets/dashboard_topbar.dart';

void main() {
  group('DashboardTopbar account menu', () {
    testWidgets('opens with account details and invokes platform logout', (
      tester,
    ) async {
      var logoutInvoked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: ForuiTheme(
            data: NetSalesForuiThemes.light,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 960,
                    height: 72,
                    child: DashboardTopbar(
                      height: 72,
                      profile: const DashboardUserProfile(
                        name: 'مسؤول المنصة',
                        subtitle: 'Super Admin',
                        email: 'admin@netsales.example',
                        phoneNumber: '+967700000000',
                        accountStatus: 'حساب نشط',
                        isActive: true,
                        twoFactorEnabled: true,
                      ),
                      onProfileLogout: () => logoutInvoked = true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('مسؤول المنصة'), findsOneWidget);

      final accountTrigger = find.byKey(
        const ValueKey<String>('platform-account-trigger'),
      );
      final triggerSizeBeforeHover = tester.getSize(accountTrigger);
      final mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        buttons: 0,
      );
      await mouse.moveTo(tester.getCenter(accountTrigger));
      await tester.pump();
      expect(tester.getSize(accountTrigger), triggerSizeBeforeHover);
      final hoverSurface = tester.widget<AnimatedContainer>(
        find.byKey(
          const ValueKey<String>('platform-account-trigger-surface'),
        ),
      );
      final hoverDecoration = hoverSurface.decoration! as BoxDecoration;
      expect(
        hoverDecoration.color,
        AppColors.lightColors.surfaceContainer,
      );
      await mouse.removePointer();

      await tester.tap(find.text('مسؤول المنصة'));
      await tester.pumpAndSettle();

      expect(find.text('بيانات الحساب'), findsOneWidget);
      expect(find.text('admin@netsales.example'), findsOneWidget);
      expect(find.text('+967700000000'), findsOneWidget);
      expect(find.text('التحقق بخطوتين مفعّل'), findsOneWidget);
      expect(find.text('تسجيل الخروج من المنصة'), findsOneWidget);

      await tester.tap(find.text('تسجيل الخروج من المنصة'));
      await tester.pumpAndSettle();

      expect(logoutInvoked, isTrue);
    });

    testWidgets('quick navigation selects an enabled destination', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      String? selectedDestination;

      await tester.pumpWidget(
        MaterialApp(
          home: ForuiTheme(
            data: NetSalesForuiThemes.light,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox.expand(
                child: DashboardShell(
                  config: const DashboardLayoutConfig(
                    mobileBreakpoint: 900,
                  ),
                  navigation: const DashboardNavigationSection(
                    items: [
                      DashboardNavigationItem(
                        id: 'overview',
                        label: 'لوحة التحكم',
                        icon: FLucideIcons.layoutDashboard,
                      ),
                    ],
                    groups: [
                      DashboardNavigationGroup(
                        id: 'entity-management',
                        label: 'إدارة الكيانات',
                        icon: FLucideIcons.layers3,
                        items: [
                          DashboardNavigationItem(
                            id: 'networks-directory',
                            label: 'الشبكات',
                            icon: FLucideIcons.network,
                          ),
                        ],
                      ),
                    ],
                  ),
                  selectedNavigationId: 'overview',
                  onNavigationSelected: (id) => selectedDestination = id,
                  child: const Center(child: Text('محتوى الاختبار')),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final trigger = find.byKey(
        const ValueKey<String>('dashboard-quick-navigation-trigger'),
      );
      final sizeBeforeHover = tester.getSize(trigger);
      final mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        buttons: 0,
      );
      await mouse.moveTo(tester.getCenter(trigger));
      await tester.pump();
      expect(tester.getSize(trigger), sizeBeforeHover);

      final hoverSurface = tester.widget<AnimatedContainer>(
        find.byKey(
          const ValueKey<String>(
            'dashboard-quick-navigation-trigger-surface',
          ),
        ),
      );
      expect(
        (hoverSurface.decoration! as BoxDecoration).color,
        AppColors.lightColors.surfaceContainer,
      );
      await mouse.removePointer();

      await tester.tap(trigger);
      await tester.pumpAndSettle();

      final networkDestination = find.byKey(
        const ValueKey<String>('quick-navigation-item-networks-directory'),
      );
      expect(networkDestination, findsOneWidget);

      await tester.tap(networkDestination);
      await tester.pumpAndSettle();

      expect(selectedDestination, 'networks-directory');
    });

    testWidgets('handles a status label without an active flag', (tester) async {
      tester.view.physicalSize = const Size(900, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: ForuiTheme(
            data: NetSalesForuiThemes.light,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 900,
                    height: 72,
                    child: DashboardTopbar(
                      height: 72,
                      profile: const DashboardUserProfile(
                        name: 'مشرف',
                        accountStatus: 'الحالة قيد المراجعة',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('مشرف'));
      await tester.pumpAndSettle();

      expect(find.text('الحالة قيد المراجعة'), findsOneWidget);
    });
  });
}
