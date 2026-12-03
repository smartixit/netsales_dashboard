import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/core/themes/forui_themes.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/src/models/dashboard_navigation_item.dart';
import 'package:netsales_dashboard/widgets/dashboard_layout/src/widgets/dashboard_sidebar.dart';

void main() {
  group('DashboardSidebar', () {
    testWidgets('opens the entity accordion when a child route is active', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ForuiTheme(
          data: NetSalesForuiThemes.light,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 264,
              height: 640,
              child: DashboardSidebar(
                navigation: DashboardNavigationSection(
                  items: const [
                    DashboardNavigationItem(
                      id: 'overview',
                      label: 'لوحة التحكم',
                      icon: FLucideIcons.layoutDashboard,
                    ),
                  ],
                  groups: const [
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
                        DashboardNavigationItem(
                          id: 'network-review',
                          label: 'مراجعة الشبكات',
                          icon: FLucideIcons.clipboardCheck,
                        ),
                      ],
                    ),
                  ],
                ),
                selectedNavigationId: 'network-review',
                onNavigationSelected: (_) {},
              ),
            ),
          ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('إدارة الكيانات'), findsOneWidget);
      expect(find.text('الشبكات').hitTestable(), findsOneWidget);
      expect(find.text('مراجعة الشبكات'), findsOneWidget);
    });

    testWidgets('allows the entity accordion to be collapsed and expanded', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ForuiTheme(
          data: NetSalesForuiThemes.light,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 264,
              height: 640,
              child: DashboardSidebar(
                navigation: const DashboardNavigationSection(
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
                        DashboardNavigationItem(
                          id: 'network-review',
                          label: 'مراجعة الشبكات',
                          icon: FLucideIcons.clipboardCheck,
                        ),
                      ],
                    ),
                  ],
                ),
                selectedNavigationId: 'overview',
                onNavigationSelected: (_) {},
              ),
            ),
          ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('الشبكات').hitTestable(), findsNothing);

      await tester.tap(find.text('إدارة الكيانات'));
      await tester.pumpAndSettle();
      expect(find.text('الشبكات'), findsOneWidget);

      await tester.tap(find.text('إدارة الكيانات'));
      await tester.pumpAndSettle();
      expect(find.text('الشبكات').hitTestable(), findsNothing);
    });

    testWidgets('keeps collapsed navigation icons inside the sidebar width', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ForuiTheme(
          data: NetSalesForuiThemes.light,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 76,
              height: 640,
              child: DashboardSidebar(
                collapsed: true,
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
                        DashboardNavigationItem(
                          id: 'network-review',
                          label: 'مراجعة الشبكات',
                          icon: FLucideIcons.clipboardCheck,
                        ),
                      ],
                    ),
                  ],
                ),
                selectedNavigationId: 'networks-directory',
                onNavigationSelected: (_) {},
              ),
            ),
          ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
