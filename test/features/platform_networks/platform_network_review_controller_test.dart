import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_review_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/approve_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_pending_networks_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_review_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/reject_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_review_controller.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

void main() {
  final permissions = PermissionService.to;

  setUp(() => permissions.clear());
  tearDown(() => permissions.clear());

  PlatformNetworkReviewController createController(
    _FakePlatformNetworkReviewRepository repository,
  ) {
    final controller = PlatformNetworkReviewController(
      GetPendingNetworksUseCase(repository),
      GetPlatformNetworkReviewUseCase(repository),
      ApprovePlatformNetworkUseCase(repository),
      RejectPlatformNetworkUseCase(repository),
      _NoopCommercialController(),
    );
    controller.onInit();
    return controller;
  }

  group('PlatformNetworkReviewController', () {
    test('does not query the repository without platform view permission', () async {
      final repository = _FakePlatformNetworkReviewRepository();
      final controller = createController(repository);

      await controller.loadPendingNetworks();

      expect(repository.pendingCalls, 0);
      expect(controller.pendingNetworks, isEmpty);
      expect(controller.errorMessage.value, 'لا تملك صلاحية عرض طلبات الشبكات.');

      controller.onClose();
    });

    test('ignores an older queue response after a newer search response', () async {
      permissions.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const [AppPermissions.networksView],
        isPlatformContext: true,
      );
      final repository = _FakePlatformNetworkReviewRepository();
      final olderResponse = Completer<PlatformNetworkReviewPageEntity>();
      final newerResponse = Completer<PlatformNetworkReviewPageEntity>();
      repository.pendingResponses
        ..add(olderResponse.future)
        ..add(newerResponse.future);
      final controller = createController(repository);

      final olderRequest = controller.loadPendingNetworks();
      final newerRequest = controller.loadPendingNetworks();

      newerResponse.complete(_page([_network(2, 'النتيجة الأحدث')]));
      await newerRequest;
      olderResponse.complete(_page([_network(1, 'النتيجة القديمة')]));
      await olderRequest;

      expect(controller.pendingNetworks, hasLength(1));
      expect(controller.pendingNetworks.single.id, 2);
      expect(controller.pendingNetworks.single.name, 'النتيجة الأحدث');

      controller.onClose();
    });

    test('clears stale detail while the newly selected network is loading', () async {
      permissions.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const [AppPermissions.networksView],
        isPlatformContext: true,
      );
      final repository = _FakePlatformNetworkReviewRepository();
      final olderResponse = Completer<PlatformNetworkReviewEntity>();
      final newerResponse = Completer<PlatformNetworkReviewEntity>();
      repository.detailResponses
        ..add(olderResponse.future)
        ..add(newerResponse.future);
      final controller = createController(repository);

      final olderRequest = controller.selectNetwork(1);
      expect(controller.selectedNetwork.value, isNull);
      final newerRequest = controller.selectNetwork(2);
      expect(controller.selectedNetwork.value, isNull);

      newerResponse.complete(_network(2, 'الشبكة الجديدة'));
      await newerRequest;
      olderResponse.complete(_network(1, 'الشبكة القديمة'));
      await olderRequest;

      expect(controller.selectedNetwork.value?.id, 2);
      expect(controller.selectedNetwork.value?.name, 'الشبكة الجديدة');
      expect(controller.isDetailLoading.value, isFalse);

      controller.onClose();
    });

    test('preserves backend operation message after network approval', () async {
      permissions.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const [
          AppPermissions.networksView,
          AppPermissions.networksApprove,
        ],
        isPlatformContext: true,
      );
      final repository = _FakePlatformNetworkReviewRepository()
        ..network = _network(7, 'شبكة الاختبار');
      final controller = createController(repository);

      await controller.selectNetwork(7);
      await controller.approveSelectedNetwork();

      expect(controller.selectedNetwork.value?.status, NetworkStatus.active);
      expect(controller.operationMessage.value, 'تم اعتماد الشبكة من الباكيند.');
      expect(repository.approvedNetworkId, 7);

      controller.onClose();
    });

    test('preserves backend rejection message and supplied reason', () async {
      permissions.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const [
          AppPermissions.networksView,
          AppPermissions.networksReject,
        ],
        isPlatformContext: true,
      );
      final repository = _FakePlatformNetworkReviewRepository()
        ..network = _network(9, 'شبكة مرفوضة');
      final controller = createController(repository);

      await controller.selectNetwork(9);
      controller.rejectionReasonController.text = 'بيانات التسجيل غير مكتملة';
      await controller.rejectSelectedNetwork();

      expect(controller.selectedNetwork.value?.status, NetworkStatus.rejected);
      expect(controller.operationMessage.value, 'تم رفض الشبكة من الباكيند.');
      expect(repository.rejectedNetworkId, 9);
      expect(repository.rejectionReason, 'بيانات التسجيل غير مكتملة');

      controller.onClose();
    });
  });
}

PlatformNetworkReviewPageEntity _page(List<PlatformNetworkReviewEntity> items) =>
    PlatformNetworkReviewPageEntity(
      items: items,
      nextCursor: null,
      previousCursor: null,
    );

PlatformNetworkReviewEntity _network(int id, String name, {
  NetworkStatus status = NetworkStatus.pending,
}) =>
    PlatformNetworkReviewEntity(
      id: id,
      name: name,
      networkUuid: 'network-$id',
      status: status,
      statusLabel: status.name,
      holderName: null,
      phoneNumber: null,
      email: null,
      address: null,
      governorate: null,
      directorate: null,
      createdAt: null,
      approvedAt: null,
      rejectedAt: null,
      rejectionReason: null,
      logoUrl: null,
    );

class _FakePlatformNetworkReviewRepository
    implements PlatformNetworkReviewRepository {
  final List<Future<PlatformNetworkReviewPageEntity>> pendingResponses = [];
  final List<Future<PlatformNetworkReviewEntity>> detailResponses = [];
  int pendingCalls = 0;
  int? approvedNetworkId;
  int? rejectedNetworkId;
  String? rejectionReason;
  PlatformNetworkReviewEntity? network;

  @override
  Future<PlatformNetworkReviewPageEntity> getPendingNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) {
    pendingCalls++;
    if (pendingResponses.isNotEmpty) return pendingResponses.removeAt(0);
    return Future.value(_page(const []));
  }

  @override
  Future<PlatformNetworkReviewEntity> getNetwork(int networkId) {
    if (detailResponses.isNotEmpty) return detailResponses.removeAt(0);
    final selected = network;
    if (selected == null || selected.id != networkId) {
      throw StateError('Unexpected network id: $networkId');
    }
    return Future.value(selected);
  }

  @override
  Future<OperationResult<PlatformNetworkReviewEntity>> approveNetwork(
    int networkId,
  ) async {
    approvedNetworkId = networkId;
    final approved = _network(
      networkId,
      network?.name ?? 'شبكة الاختبار',
      status: NetworkStatus.active,
    );
    network = approved;
    return OperationResult<PlatformNetworkReviewEntity>(
      data: approved,
      message: 'تم اعتماد الشبكة من الباكيند.',
    );
  }

  @override
  Future<OperationResult<PlatformNetworkReviewEntity>> rejectNetwork({
    required int networkId,
    required String reason,
  }) async {
    rejectedNetworkId = networkId;
    rejectionReason = reason;
    final rejected = _network(
      networkId,
      'شبكة مرفوضة',
      status: NetworkStatus.rejected,
    );
    network = rejected;
    return OperationResult<PlatformNetworkReviewEntity>(
      data: rejected,
      message: 'تم رفض الشبكة من الباكيند.',
    );
  }
}

class _NoopCommercialController implements PlatformNetworkCommercialController {
  @override
  void clear() {}

  @override
  Future<void> load(int networkId, {bool force = false}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
