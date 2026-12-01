import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:forui_assets/forui_assets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';
import 'package:netsales_dashboard/core/services/theme_service.dart';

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
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF353535),
              ),
              alignment: Alignment.center,
              child: const Icon(FLucideIcons.userRound, size: 17),
            ),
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
              variant: FButtonVariant.ghost,
              onPress: () async {
                await SessionService.to.terminateSession();
                await Get.offAllNamed<void>('/login');
              },
              child: const Icon(FLucideIcons.logOut),
            ),
          ]),
        ),
        child: const Padding(
          padding: EdgeInsetsDirectional.fromSTEB(12, 8, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SidebarEntry(icon: FLucideIcons.layoutDashboard, label: 'لوحة التحكم', selected: true),
              _SidebarEntry(icon: FLucideIcons.users, label: 'المستخدمون'),
              _SidebarEntry(icon: FLucideIcons.network, label: 'الشبكات'),
              _SidebarEntry(icon: FLucideIcons.store, label: 'نقاط البيع'),
              _SidebarEntry(icon: FLucideIcons.creditCard, label: 'الاشتراكات والفوترة'),
              _SidebarEntry(icon: FLucideIcons.headset, label: 'الدعم الفني'),
              _SidebarEntry(icon: FLucideIcons.shieldCheck, label: 'الأمان والتدقيق'),
              _SidebarEntry(icon: FLucideIcons.settings, label: 'إعدادات المنصة'),
            ],
          ),
        ),
      ),
      child: child,
    );
  }
}

class _SidebarEntry extends StatelessWidget {
  const _SidebarEntry({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 5),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(
      color: selected ? const Color(0xFF262626) : const Color(0x00000000),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Row(children: [
      Icon(icon, size: 18, color: selected ? const Color(0xFFFFFFFF) : const Color(0xFFAAAAAA)),
      const SizedBox(width: 11),
      Expanded(child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: selected ? const Color(0xFFFFFFFF) : const Color(0xFFB8B8B8),
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      )),
    ]),
  );
}
