import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/presentation/enums/semantic_tone.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_agreement_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_event_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_directory_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_agreements_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_directory_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_events_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_relationships_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_directory_controller.dart';

void main() {
  final permissions = PermissionService.to;

  setUp(() {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [
        AppPermissions.networksView,
        AppPermissions.networkViewPosAgreements,
        AppPermissions.networkViewPosLinkEvents,
      ],
      isPlatformContext: true,
    );
  });

  tearDown(() => permissions.clear());

  PlatformNetworkDirectoryController createController(
    _FakePlatformNetworkDirectoryRepository repository,
  ) {
    return PlatformNetworkDirectoryController(
      GetPlatformNetworkDirectoryUseCase(repository),
      GetPlatformNetworkRelationshipsUseCase(repository),
      GetPlatformNetworkAgreementsUseCase(repository),
      GetPlatformNetworkEventsUseCase(repository),
    );
  }

  group('PlatformNetworkDirectoryController', () {
    test('exposes only safe lifecycle transitions for each network state', () {
      permissions.updateAccess(
        roleKey: AppRoles.superAdmin,
        permissions: const [
          AppPermissions.networksView,
          AppPermissions.networksPlatformSetStatus,
        ],
        isPlatformContext: true,
      );
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );

      expect(
        controller.statusTransitionsFor('ACTIVE'),
        [NetworkStatus.inactive, NetworkStatus.banned],
      );
      expect(
        controller.statusTransitionsFor('INACTIVE'),
        [NetworkStatus.active, NetworkStatus.banned],
      );
      expect(
        controller.statusTransitionsFor('BANNED'),
        [NetworkStatus.inactive],
      );
      expect(controller.statusTransitionsFor('PENDING'), isEmpty);
      expect(controller.statusTransitionsFor('REJECTED'), isEmpty);
      expect(controller.statusTransitionsFor('FUTURE_STATE'), isEmpty);

      controller.onClose();
    });

    test('does not expose lifecycle transitions without platform permission', () {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );

      expect(controller.statusTransitionsFor('ACTIVE'), isEmpty);

      controller.onClose();
    });

    test('exposes recycle-bin navigation only to restore-capable platform roles', () {
      permissions.updateAccess(
        roleKey: AppRoles.superAdmin,
        permissions: const [
          AppPermissions.networksView,
          AppPermissions.networksPlatformRestore,
        ],
        isPlatformContext: true,
      );
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );

      expect(controller.viewData.canViewTrash, isTrue);
      controller.openTrash();
      expect(controller.viewData.isTrashView, isTrue);
      controller.exitTrash();
      expect(controller.viewData.isTrashView, isFalse);

      controller.onClose();
    });

    test('allows optional column visibility changes but protects identity and actions', () {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );

      controller.toggleColumnVisibility('owner');
      expect(
        controller.gridSource.columns
            .singleWhere((column) => column.name == 'owner')
            .visible,
        isFalse,
      );

      controller
        ..toggleColumnVisibility('owner')
        ..toggleColumnVisibility('network')
        ..toggleColumnVisibility('actions');

      expect(
        controller.gridSource.columns
            .singleWhere((column) => column.name == 'owner')
            .visible,
        isTrue,
      );
      expect(
        controller.gridSource.columns
            .singleWhere((column) => column.name == 'network')
            .visible,
        isTrue,
      );
      expect(
        controller.gridSource.columns
            .singleWhere((column) => column.name == 'actions')
            .visible,
        isTrue,
      );

      controller.onClose();
    });

    test('does not open the network when the direct-management cell is tapped', () {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );
      final network = _network(81, 'شبكة الإجراءات');
      controller.gridSource.replaceRows([network]);

      controller.handleNetworkCellTap(
        DataGridCellTapDetails(
          rowColumnIndex: RowColumnIndex(1, 6),
          column: GridColumn(
            columnName: 'actions',
            label: const SizedBox.shrink(),
          ),
          globalPosition: Offset.zero,
          localPosition: Offset.zero,
          kind: PointerDeviceKind.mouse,
        ),
      );

      expect(controller.selectedNetwork.value, isNull);

      controller.onClose();
    });

    test('continues to open a network when a business cell is tapped', () {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );
      final network = _network(82, 'شبكة التفاصيل');
      controller.gridSource.replaceRows([network]);

      controller.handleNetworkCellTap(
        DataGridCellTapDetails(
          rowColumnIndex: RowColumnIndex(1, 0),
          column: GridColumn(
            columnName: 'network',
            label: const SizedBox.shrink(),
          ),
          globalPosition: Offset.zero,
          localPosition: Offset.zero,
          kind: PointerDeviceKind.mouse,
        ),
      );

      expect(controller.selectedNetwork.value?.id, network.id);

      controller.onClose();
    });

    test('uses the central network-status presentation with the server label', () {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );
      controller.selectedNetwork.value = _network(31, 'شبكة الحالة');

      expect(controller.viewData.networkStatusPresentation.label, 'نشطة');
      expect(
        controller.viewData.networkStatusPresentation.tone,
        SemanticTone.success,
      );

      controller.onClose();
    });

    test('keeps server labels for unknown future network statuses', () {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );
      controller.selectedNetwork.value = _network(
        32,
        'شبكة بحالة مستقبلية',
        status: 'FUTURE_STATUS',
        statusLabel: 'حالة مستقبلية',
      );

      final presentation = controller.viewData.networkStatusPresentation;

      expect(presentation.label, 'حالة مستقبلية');
      expect(presentation.tone, SemanticTone.neutral);
      expect(presentation.isKnown, isFalse);

      controller.onClose();
    });

    test('resets pagination cursors when search or status filters change', () {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );

      controller
        ..nextCursor.value = 'next-from-old-filter'
        ..previousCursor.value = 'previous-from-old-filter'
        ..onSearchChanged(const TextEditingValue(text: 'شبكة جديدة'));

      expect(controller.nextCursor.value, isNull);
      expect(controller.previousCursor.value, isNull);

      controller
        ..nextCursor.value = 'next-from-search-result'
        ..previousCursor.value = 'previous-from-search-result'
        ..onStatusChanged('ACTIVE');

      expect(controller.nextCursor.value, isNull);
      expect(controller.previousCursor.value, isNull);

      controller.onClose();
    });

    test('clears both server filters and pagination when filters are reset', () async {
      final controller = createController(
        _FakePlatformNetworkDirectoryRepository(),
      );
      controller
        ..search.value = 'شبكة'
        ..searchInput.value = const TextEditingValue(text: 'شبكة')
        ..status.value = 'PENDING'
        ..nextCursor.value = 'next'
        ..previousCursor.value = 'previous';

      controller.clearFilters();
      await Future<void>.delayed(Duration.zero);

      expect(controller.search.value, isEmpty);
      expect(controller.searchInput.value, TextEditingValue.empty);
      expect(controller.status.value, isNull);
      expect(controller.nextCursor.value, isNull);
      expect(controller.previousCursor.value, isNull);

      controller.onClose();
    });

    test('ignores relationship results for a previously selected network', () async {
      final repository = _FakePlatformNetworkDirectoryRepository();
      final oldResponse = Completer<PlatformNetworkRelationshipsPageEntity>();
      final newResponse = Completer<PlatformNetworkRelationshipsPageEntity>();
      repository.relationshipResponses
        ..add(oldResponse.future)
        ..add(newResponse.future);
      final controller = createController(repository);

      final oldRequest = controller.openNetwork(_network(1, 'الشبكة القديمة'));
      final newRequest = controller.openNetwork(_network(2, 'الشبكة الحالية'));

      newResponse.complete(_relationships([_relationship(2, 22)]));
      await newRequest;
      oldResponse.complete(_relationships([_relationship(1, 11)]));
      await oldRequest;

      expect(controller.selectedNetwork.value?.id, 2);
      expect(controller.relationships, hasLength(1));
      expect(controller.relationships.single.networkId, 2);
      expect(controller.isLoadingRelationships.value, isFalse);

      controller.onClose();
    });

    test('ignores agreement results for a previously selected relationship', () async {
      final repository = _FakePlatformNetworkDirectoryRepository();
      final relationshipsResponse =
          Completer<PlatformNetworkRelationshipsPageEntity>();
      final oldAgreementResponse =
          Completer<PlatformNetworkAgreementsPageEntity>();
      final newAgreementResponse =
          Completer<PlatformNetworkAgreementsPageEntity>();
      repository.relationshipResponses.add(relationshipsResponse.future);
      repository.agreementResponses
        ..add(oldAgreementResponse.future)
        ..add(newAgreementResponse.future);
      final controller = createController(repository);

      final networkRequest = controller.openNetwork(_network(7, 'الشبكة'));
      relationshipsResponse.complete(
        _relationships([_relationship(7, 71), _relationship(7, 72)]),
      );
      await networkRequest;

      final oldSelection =
          controller.selectRelationship(_relationship(7, 71));
      final newSelection =
          controller.selectRelationship(_relationship(7, 72));

      newAgreementResponse.complete(_agreements([_agreement(72, 72)]));
      await newSelection;
      oldAgreementResponse.complete(_agreements([_agreement(71, 71)]));
      await oldSelection;

      expect(controller.selectedRelationship.value?.id, 72);
      expect(controller.agreements, hasLength(1));
      expect(controller.agreements.single.id, 72);
      expect(controller.isLoadingAgreements.value, isFalse);

      controller.onClose();
    });

    test('ignores event results for a previously selected relationship', () async {
      permissions.updateAccess(
        roleKey: AppRoles.superAdmin,
        permissions: const [
          AppPermissions.networksView,
          AppPermissions.networkViewPosLinkEvents,
        ],
        isPlatformContext: true,
      );

      final repository = _FakePlatformNetworkDirectoryRepository();
      final oldResponse = Completer<PlatformNetworkEventsPageEntity>();
      final newResponse = Completer<PlatformNetworkEventsPageEntity>();
      repository.eventResponses
        ..add(oldResponse.future)
        ..add(newResponse.future);
      final controller = createController(repository);

      await controller.openNetwork(_network(7, 'الشبكة'));
      final oldSelection =
          controller.selectRelationship(_relationship(7, 71));
      final newSelection =
          controller.selectRelationship(_relationship(7, 72));

      newResponse.complete(_events([_event(72, 72)]));
      await newSelection;
      oldResponse.complete(_events([_event(71, 71)]));
      await oldSelection;

      expect(controller.selectedRelationship.value?.id, 72);
      expect(controller.events, hasLength(1));
      expect(controller.events.single.id, 72);
      expect(controller.isLoadingEvents.value, isFalse);

      controller.onClose();
    });
  });
}

PlatformNetworkDirectoryEntity _network(
  int id,
  String name, {
  String status = 'ACTIVE',
  String statusLabel = 'نشطة',
}) => PlatformNetworkDirectoryEntity(
      id: id,
      name: name,
      networkUuid: 'network-$id',
      status: status,
      statusLabel: statusLabel,
      holderName: null,
      phoneNumber: null,
      email: null,
      address: null,
      governorate: null,
      directorate: null,
      createdAt: null,
      logoUrl: null,
    );

PlatformNetworkRelationshipEntity _relationship(int networkId, int id) =>
    PlatformNetworkRelationshipEntity(
      id: id,
      networkId: networkId,
      posId: id + 100,
      isActive: true,
      posName: 'نقطة $id',
      posUuid: 'pos-$id',
    );

PlatformNetworkAgreementEntity _agreement(int id, int relationshipId) =>
    PlatformNetworkAgreementEntity(
      id: id,
      relationshipId: relationshipId,
      version: 1,
      title: 'اتفاقية $id',
      terms: 'الشروط',
      status: 'ACTIVE',
      validityState: 'VALID',
    );

PlatformNetworkEventEntity _event(int id, int relationshipId) =>
    PlatformNetworkEventEntity(
      id: id,
      relationshipId: relationshipId,
      eventType: 'LINK_UPDATED_$id',
    );

PlatformNetworkRelationshipsPageEntity _relationships(
  List<PlatformNetworkRelationshipEntity> items,
) => PlatformNetworkRelationshipsPageEntity(
  items: items,
  nextCursor: null,
  previousCursor: null,
);

PlatformNetworkAgreementsPageEntity _agreements(
  List<PlatformNetworkAgreementEntity> items,
) => PlatformNetworkAgreementsPageEntity(
  items: items,
  nextCursor: null,
  previousCursor: null,
);

PlatformNetworkEventsPageEntity _events(
  List<PlatformNetworkEventEntity> items,
) => PlatformNetworkEventsPageEntity(
  items: items,
  nextCursor: null,
  previousCursor: null,
);

class _FakePlatformNetworkDirectoryRepository
    implements PlatformNetworkDirectoryRepository {
  final List<Future<PlatformNetworkRelationshipsPageEntity>>
      relationshipResponses = [];
  final List<Future<PlatformNetworkAgreementsPageEntity>>
      agreementResponses = [];
  final List<Future<PlatformNetworkEventsPageEntity>> eventResponses = [];

  @override
  Future<PlatformNetworkDirectoryPageEntity> getNetworks({
    String? cursor,
    String? search,
    String? status,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) async =>
      const PlatformNetworkDirectoryPageEntity(
        items: [],
        nextCursor: null,
        previousCursor: null,
      );

  @override
  Future<PlatformNetworkRelationshipsPageEntity> getRelationships({
    required int networkId,
    String? cursor,
  }) {
    if (relationshipResponses.isNotEmpty) {
      return relationshipResponses.removeAt(0);
    }
    return Future.value(_relationships([]));
  }

  @override
  Future<PlatformNetworkAgreementsPageEntity> getAgreements({
    required int relationshipId,
    String? cursor,
  }) {
    if (agreementResponses.isNotEmpty) {
      return agreementResponses.removeAt(0);
    }
    return Future.value(_agreements([]));
  }

  @override
  Future<PlatformNetworkEventsPageEntity> getEvents({
    required int relationshipId,
    String? cursor,
  }) {
    if (eventResponses.isNotEmpty) {
      return eventResponses.removeAt(0);
    }
    return Future.value(_events([]));
  }
}
