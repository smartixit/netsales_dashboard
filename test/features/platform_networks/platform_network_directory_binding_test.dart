import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/manage_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/manage_platform_network_member_security_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/bindings/platform_network_directory_binding.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_directory_controller.dart';

void main() {
  setUp(() {
    PermissionService.instance.clear();
  });

  tearDown(() {
    Get.reset();
    PermissionService.instance.clear();
  });

  test(
    'resolves the directory controller with its registered management use case',
    () {
      PlatformNetworkDirectoryBinding().dependencies();

      expect(Get.isRegistered<ManagePlatformNetworkUseCase>(), isTrue);
      expect(Get.isRegistered<ManagePlatformNetworkUseCase?>(), isFalse);

      final controller = Get.find<PlatformNetworkDirectoryController>();
      final securityController =
          Get.find<PlatformNetworkMemberSecurityController>();

      expect(controller, isA<PlatformNetworkDirectoryController>());
      expect(securityController, isA<PlatformNetworkMemberSecurityController>());
      expect(
        Get.isRegistered<ManagePlatformNetworkMemberSecurityUseCase>(),
        isTrue,
      );
    },
  );
}
