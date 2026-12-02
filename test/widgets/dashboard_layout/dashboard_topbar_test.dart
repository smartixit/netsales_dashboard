import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/core/themes/forui_themes.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/src/models/dashboard_user_profile.dart';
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
  });
}
