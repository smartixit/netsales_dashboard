import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_directory_table.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_details_content.dart';

class PlatformNetworkDirectoryContent extends StatelessWidget {
  const PlatformNetworkDirectoryContent({
    required this.data,
    required this.callbacks,
    required this.memberSecurityController,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;
  final PlatformNetworkMemberSecurityController memberSecurityController;

  @override
  Widget build(BuildContext context) {
    if (data.section == PlatformNetworkDirectorySection.details) {
      final network = data.selectedNetwork;
      if (network == null) return const SizedBox.shrink();

      return PlatformNetworkDetailsContent(
        data: data,
        callbacks: callbacks,
        network: network,
        memberSecurityController: memberSecurityController,
      );
    }

    return PlatformNetworkDirectoryTable(
      data: data,
      callbacks: callbacks,
    );
  }
}
