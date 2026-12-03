import 'package:get/get.dart';
import 'package:netsales_dashboard/core/di/register_lazy_if_absent.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_directory_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_directory_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/data/repositories/platform_network_directory_repository_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_management_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_management_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/data/repositories/platform_network_management_repository_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_management_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/manage_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_directory_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_agreements_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_directory_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_events_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_relationships_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_member_security_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_member_security_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/data/repositories/platform_network_member_security_repository_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_member_security_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/manage_platform_network_member_security_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_directory_controller.dart';

class PlatformNetworkDirectoryBinding extends Bindings {
  @override
  void dependencies() {
    registerLazyIfAbsent<PlatformNetworkDirectoryRemoteDataSource>(
      () => const PlatformNetworkDirectoryRemoteDataSourceImpl(),
    );
    registerLazyIfAbsent<PlatformNetworkDirectoryRepository>(
      () => PlatformNetworkDirectoryRepositoryImpl(Get.find()),
    );
    registerLazyIfAbsent<GetPlatformNetworkDirectoryUseCase>(
      () => GetPlatformNetworkDirectoryUseCase(Get.find()),
    );
    registerLazyIfAbsent<GetPlatformNetworkRelationshipsUseCase>(
      () => GetPlatformNetworkRelationshipsUseCase(Get.find()),
    );
    registerLazyIfAbsent<GetPlatformNetworkAgreementsUseCase>(
      () => GetPlatformNetworkAgreementsUseCase(Get.find()),
    );
    registerLazyIfAbsent<GetPlatformNetworkEventsUseCase>(
      () => GetPlatformNetworkEventsUseCase(Get.find()),
    );
    registerLazyIfAbsent<PlatformNetworkManagementRemoteDataSource>(
      () => const PlatformNetworkManagementRemoteDataSourceImpl(),
    );
    registerLazyIfAbsent<PlatformNetworkManagementRepository>(
      () => PlatformNetworkManagementRepositoryImpl(Get.find()),
    );
    registerLazyIfAbsent<ManagePlatformNetworkUseCase>(
      () => ManagePlatformNetworkUseCase(Get.find()),
    );
    registerLazyIfAbsent<PlatformNetworkMemberSecurityRemoteDataSource>(
      () => const PlatformNetworkMemberSecurityRemoteDataSourceImpl(),
    );
    registerLazyIfAbsent<PlatformNetworkMemberSecurityRepository>(
      () => PlatformNetworkMemberSecurityRepositoryImpl(Get.find()),
    );
    registerLazyIfAbsent<ManagePlatformNetworkMemberSecurityUseCase>(
      () => ManagePlatformNetworkMemberSecurityUseCase(Get.find()),
    );
    registerLazyIfAbsent<PlatformNetworkMemberSecurityController>(
      () => PlatformNetworkMemberSecurityController(Get.find()),
    );
    registerLazyIfAbsent<PlatformNetworkDirectoryController>(
      () => PlatformNetworkDirectoryController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find<ManagePlatformNetworkUseCase>(),
      ),
    );
  }
}
