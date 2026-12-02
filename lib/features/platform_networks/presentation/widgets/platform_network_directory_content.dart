import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_directory_table.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_details_content.dart';

class PlatformNetworkDirectoryContent extends StatelessWidget {
  const PlatformNetworkDirectoryContent({
    required this.data,
    required this.callbacks,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;

  @override
  Widget build(BuildContext context) {
    if (data.section == PlatformNetworkDirectorySection.details) {
      final network = data.selectedNetwork;
      if (network == null) return const SizedBox.shrink();

      return PlatformNetworkDetailsContent(
        data: data,
        callbacks: callbacks,
        network: network,
      );
    }

    return PlatformNetworkDirectoryTable(
      data: data,
      callbacks: callbacks,
    );
  }
}
