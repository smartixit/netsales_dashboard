import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/screens/platform_dashboard_screen.dart';

/// The network-directory route intentionally reuses the platform dashboard
/// shell so direct navigation and sidebar navigation share one breadcrumb
/// hierarchy and one page header.
class PlatformNetworkDirectoryScreen extends StatelessWidget {
  const PlatformNetworkDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlatformDashboardScreen();
}
