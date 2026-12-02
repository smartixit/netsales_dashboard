import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';

class PlatformNetworkDirectoryPageEntity {
  const PlatformNetworkDirectoryPageEntity({required this.items, required this.nextCursor, required this.previousCursor});
  final List<PlatformNetworkDirectoryEntity> items;
  final String? nextCursor;
  final String? previousCursor;
}
