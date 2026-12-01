import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:forui_assets/forui_assets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';

class PlatformDashboardShell extends StatelessWidget {
  const PlatformDashboardShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = SessionService.to.currentUser;
    return FScaffold(
      sidebar: FSidebar.raw(
        header: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 22, 18, 18),
          child: Row(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text('N', style: TextStyle(
                color: Color(0xFFFFFFFF), fontWeight: FontWeight.w800, fontSize: 20,
              )),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NetSales', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 3),
                Text('إدارة المنصة', style: TextStyle(fontSize: 11)),
              ],
            ),
          ]),
        ),
        footer: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            const CircleAvatar(radius: 17, child: Icon(FLucideIcons.userRound, size: 17)),
            const SizedBox(width: 10),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.userFullName ?? 'مستخدم المنصة',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
                Text(user?.role?.roleName ?? 'حساب إداري',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            )),
            FButton.icon(
              style: FButtonStyle.ghost(),
              onPress: () async {
                await SessionService.to.terminateSession();
                await Get.offAllNamed<void>('/login');
              },
              child: const Icon(FIcons.logOut),
            ),
          ]),
        ),
        child: const Padding(
          padding: EdgeInsetsDirectional.fromSTEB(12, 8, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SidebarEntry(icon: FIcons.layoutDashboard, label: 'لوحة التحكم', selected: true),
              _SidebarEntry(icon: FIcons.users, label: 'المستخدمون'),
              _SidebarEntry(icon: FIcons.network, label: 'الشبكات'),
              _SidebarEntry(icon: FIcons.store, label: 'نقاط البيع'),
              _SidebarEntry(icon: FIcons.creditCard, label: 'الاشتراكات والفوترة'),
              _SidebarEntry(icon: FIcons.headset, label: 'الدعم الفني'),
              _SidebarEntry(icon: FIcons.shieldCheck, label: 'الأمان والتدقيق'),
              Spacer(),
              _SidebarEntry(icon: FIcons.settings, label: 'إعدادات المنصة'),
            ],
          ),
        ),
      ),
      child: child,
    );
  }
}

class _SidebarEntry extends StatelessWidget {
  const _SidebarEntry({required this.icon, required this.label, this.selected = false});
  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: FButton(
      style: selected ? FButtonStyle.primary() : FButtonStyle.ghost(),
      onPress: () {},
      child: Row(children: [
        Icon(icon, size: 18),
        const SizedBox(width: 11),
        Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ]),
    ),
  );
}