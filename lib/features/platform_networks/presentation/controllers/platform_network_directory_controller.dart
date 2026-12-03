import 'dart:async';

import 'package:flutter/services.dart' show TextEditingValue, TextSelection;
import 'package:flutter/widgets.dart' show ScrollController, TextEditingController;
import 'package:get/get.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/core/themes/app_motion.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_agreement_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_event_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/manage_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_agreements_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_directory_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_events_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_relationships_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_history_item_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_grid_query_mapper.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/adapters/platform_network_directory_grid_source.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';

class PlatformNetworkDirectoryController extends GetxController {
  PlatformNetworkDirectoryController(
    this._getNetworks,
    this._getRelationships,
    this._getAgreements,
    this._getEvents, [
      this._manageNetwork,
    ]
  );

  final GetPlatformNetworkDirectoryUseCase _getNetworks;
  final GetPlatformNetworkRelationshipsUseCase _getRelationships;
  final GetPlatformNetworkAgreementsUseCase _getAgreements;
  final GetPlatformNetworkEventsUseCase _getEvents;
  final ManagePlatformNetworkUseCase? _manageNetwork;
  final PermissionService _permissionService = PermissionService.to;

  final Rx<PlatformNetworkDirectorySection> section =
      PlatformNetworkDirectorySection.directory.obs;
  final RxBool isTrashView = false.obs;
  final Rx<PlatformNetworkDetailTab> tab =
      PlatformNetworkDetailTab.overview.obs;
  final RxList<PlatformNetworkDirectoryEntity> networks =
      <PlatformNetworkDirectoryEntity>[].obs;
  final RxList<PlatformNetworkDirectoryEntity> selectedNetworks =
      <PlatformNetworkDirectoryEntity>[].obs;
  final List<PlatformNetworkGridFilter> _columnFilters = [];
  final List<PlatformNetworkGridSort> _sorts = [];
  final RxList<PlatformNetworkRelationshipEntity> relationships =
      <PlatformNetworkRelationshipEntity>[].obs;
  final RxList<PlatformNetworkAgreementEntity> agreements =
      <PlatformNetworkAgreementEntity>[].obs;
  final RxList<PlatformNetworkEventEntity> events =
      <PlatformNetworkEventEntity>[].obs;
  final RxList<PlatformNetworkMemberEntity> members =
      <PlatformNetworkMemberEntity>[].obs;
  final RxList<PlatformNetworkAssignableRoleEntity> assignableRoles =
      <PlatformNetworkAssignableRoleEntity>[].obs;
  final RxnString membersNextCursor = RxnString();
  final RxnString membersPreviousCursor = RxnString();
  final RxnString membersErrorMessage = RxnString();
  final RxnString membersOperationMessage = RxnString();
  final RxnString membersOperationError = RxnString();
  final RxString membersSearch = ''.obs;
  final RxnString membersStatusFilter = RxnString();
  final RxInt membersTotal = 0.obs;
  final RxInt membersActive = 0.obs;
  final RxInt membersSuspended = 0.obs;
  final RxInt membersInvited = 0.obs;
  final RxBool isLoadingMembers = false.obs;
  final RxBool isLoadingMemberRoles = false.obs;
  final RxBool isProcessingManagement = false.obs;
  final Rxn<PlatformNetworkDirectoryEntity> selectedNetwork = Rxn();
  final Rxn<PlatformNetworkRelationshipEntity> selectedRelationship = Rxn();
  final RxString search = ''.obs;
  final Rx<TextEditingValue> searchInput = TextEditingValue.empty.obs;
  final TextEditingController searchController = TextEditingController();
  final ScrollController statusFilterScrollController = ScrollController();
  final ScrollController membersStatusScrollController = ScrollController();
  final RxnString status = RxnString();
  final RxnString nextCursor = RxnString();
  final RxnString previousCursor = RxnString();
  final RxnString relationshipsNextCursor = RxnString();
  final RxnString agreementsNextCursor = RxnString();
  final RxnString eventsNextCursor = RxnString();
  final RxBool isLoading = false.obs;
  final RxBool isLoadingRelationships = false.obs;
  final RxBool isLoadingAgreements = false.obs;
  final RxBool isLoadingEvents = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString detailErrorMessage = RxnString();

  Timer? _searchDebounce;
  Timer? _membersSearchDebounce;
  int _membersRequestGeneration = 0;
  String? _membersCurrentCursor;
  int _requestGeneration = 0;
  String? _currentCursor;
  int _relationshipsRequestGeneration = 0;
  int _agreementsRequestGeneration = 0;
  int _eventsRequestGeneration = 0;

  bool get canViewNetworks =>
      _permissionService.canPlatform(AppPermissions.networksView);
  bool get canViewAgreements =>
      _permissionService.canPlatform(AppPermissions.networkViewPosAgreements);
  bool get canViewEvents =>
      _permissionService.canPlatform(AppPermissions.networkViewPosLinkEvents);
  bool get canEditNetwork =>
      _permissionService.canPlatform(AppPermissions.networksPlatformEdit);
  bool get canChangeNetworkStatus =>
      _permissionService.canPlatform(AppPermissions.networksPlatformSetStatus);
  bool get canDeleteNetwork =>
      _permissionService.canPlatform(AppPermissions.networksPlatformDelete);
  bool get canRestoreNetwork =>
      _permissionService.canPlatform(AppPermissions.networksPlatformRestore);
  bool get canViewTrash => canViewNetworks;
  bool get canViewNetworkMembers =>
      _permissionService.canPlatform(AppPermissions.networkMembersPlatformView);
  bool get canAddNetworkMembers =>
      _permissionService.canPlatform(AppPermissions.networkMembersPlatformCreate);
  bool get canChangeMemberRoles =>
      _permissionService.canPlatform(AppPermissions.networkMembersPlatformChangeRole);
  bool get canChangeMemberStatus =>
      _permissionService.canPlatform(AppPermissions.networkMembersPlatformChangeStatus);
  bool get canRemoveNetworkMembers =>
      _permissionService.canPlatform(AppPermissions.networkMembersPlatformDelete);
  bool get canViewMemberSecurity =>
      _permissionService.canPlatform(AppPermissions.authViewSessions) ||
      _permissionService.canPlatform(AppPermissions.authViewDevices) ||
      _permissionService.canPlatform(AppPermissions.authBanUser) ||
      _permissionService.canPlatform(AppPermissions.authBanDevice) ||
      _permissionService.canPlatform(AppPermissions.authUnbanUser) ||
      _permissionService.canPlatform(AppPermissions.authUnbanDevice) ||
      _permissionService.canPlatform(AppPermissions.authTerminateSession);

  List<NetworkStatus> statusTransitionsFor(String rawStatus) {
    if (!canChangeNetworkStatus) return const [];
    return switch (NetworkStatus.fromWire(rawStatus)) {
      NetworkStatus.active => const [NetworkStatus.inactive, NetworkStatus.banned],
      NetworkStatus.inactive => const [NetworkStatus.active, NetworkStatus.banned],
      NetworkStatus.banned => const [NetworkStatus.inactive],
      NetworkStatus.pending || NetworkStatus.rejected || NetworkStatus.unknown =>
        const [],
    };
  }

  int get currentPageCount => networks.length;
  int get activeOnPage => _countStatus(NetworkStatus.active);
  int get pendingOnPage => _countStatus(NetworkStatus.pending);
  int get rejectedOnPage => _countStatus(NetworkStatus.rejected);

  int _countStatus(NetworkStatus expected) => networks
      .where((network) => NetworkStatus.fromWire(network.status) == expected)
      .length;

  List<PlatformNetworkHistoryItemViewData> get agreementHistoryItems =>
      agreements
          .map(
            (item) => PlatformNetworkHistoryItemViewData(
              title: item.title,
              subtitle: item.reference ?? 'الإصدار ${item.version}',
              details: item.validityState,
            ),
          )
          .toList(growable: false);

  List<PlatformNetworkHistoryItemViewData> get eventHistoryItems =>
      events
          .map(
            (item) => PlatformNetworkHistoryItemViewData(
              title: item.eventType,
              subtitle: item.actorName ?? 'حدث نظامي',
              details: item.createdAt ?? '—',
            ),
          )
          .toList(growable: false);

  EnumPresentation get _selectedNetworkStatusPresentation {
    final network = selectedNetwork.value;
    if (network == null) {
      return EnumPresentation.unknown(fallbackLabel: 'غير معروف');
    }

    return EnumPresentationRegistry.resolveNetworkStatus(
      NetworkStatus.fromWire(network.status),
      serverLabel: network.statusLabel,
    );
  }

  PlatformNetworkDirectoryViewData get viewData =>
      PlatformNetworkDirectoryViewData(
        section: section.value,
        isTrashView: isTrashView.value,
        canViewTrash: canViewTrash,
        canRestoreNetwork: canRestoreNetwork,
        selectedTab: tab.value,
        selectedNetwork: selectedNetwork.value,
        networkStatusPresentation: _selectedNetworkStatusPresentation,
        searchInput: searchInput.value,
        searchController: searchController,
        statusFilter: status.value,
        statusFilterScrollController: statusFilterScrollController,
        membersStatusScrollController: membersStatusScrollController,
        currentPageCount: currentPageCount,
        activeOnPage: activeOnPage,
        pendingOnPage: pendingOnPage,
        rejectedOnPage: rejectedOnPage,
        gridSource: gridSource,
        selectedNetworks: selectedNetworks.toList(growable: false),
        isLoading: isLoading.value,
        isEmpty: networks.isEmpty,
        errorMessage: errorMessage.value,
        nextCursor: nextCursor.value,
        previousCursor: previousCursor.value,
        relationships: relationships.toList(growable: false),
        isLoadingRelationships: isLoadingRelationships.value,
        detailErrorMessage: detailErrorMessage.value,
        relationshipsNextCursor: relationshipsNextCursor.value,
        selectedRelationship: selectedRelationship.value,
        isLoadingAgreements: isLoadingAgreements.value,
        canViewAgreements: canViewAgreements,
        agreementsNextCursor: agreementsNextCursor.value,
        agreementHistoryItems: agreementHistoryItems,
        isLoadingEvents: isLoadingEvents.value,
        canViewEvents: canViewEvents,
        eventsNextCursor: eventsNextCursor.value,
        eventHistoryItems: eventHistoryItems,
        selectedHistoryTabIndex:
            tab.value == PlatformNetworkDetailTab.events ? 1 : 0,
        members: members.toList(growable: false),
        assignableRoles: assignableRoles.toList(growable: false),
        isLoadingMembers: isLoadingMembers.value,
        isLoadingMemberRoles: isLoadingMemberRoles.value,
        isProcessingManagement: isProcessingManagement.value,
        membersErrorMessage: membersErrorMessage.value,
        membersOperationMessage: membersOperationMessage.value,
        membersOperationError: membersOperationError.value,
        membersSearch: membersSearch.value,
        membersStatusFilter: membersStatusFilter.value,
        membersNextCursor: membersNextCursor.value,
        membersPreviousCursor: membersPreviousCursor.value,
        membersTotal: membersTotal.value,
        membersActive: membersActive.value,
        membersSuspended: membersSuspended.value,
        membersInvited: membersInvited.value,
        canEditNetwork: canEditNetwork,
        canChangeNetworkStatus: canChangeNetworkStatus,
        canDeleteNetwork: canDeleteNetwork,
        canViewNetworkMembers: canViewNetworkMembers,
        canAddNetworkMembers: canAddNetworkMembers,
        canChangeMemberRoles: canChangeMemberRoles,
        canChangeMemberStatus: canChangeMemberStatus,
        canRemoveNetworkMembers: canRemoveNetworkMembers,
        canViewMemberSecurity: canViewMemberSecurity,
      );

  PlatformNetworkDirectoryCallbacks get viewCallbacks =>
      PlatformNetworkDirectoryCallbacks(
        onSearchChanged: onGridSearchChanged,
        onStatusChanged: onStatusChanged,
        onSortRequested: onGridSortRequested,
        onFilterRequested: onGridFilterRequested,
        onSelectionChanged: onGridSelectionChanged,
        onClearSelection: clearSelectedNetworks,
        onBulkStatusRequested: (status, reason) =>
            unawaited(bulkUpdateSelectedNetworkStatus(status, reason)),
        onBulkDeleteRequested: () => unawaited(bulkDeleteSelectedNetworks()),
        onBulkRestoreRequested: () => unawaited(bulkRestoreSelectedNetworks()),
        onClearFilters: clearFilters,
        onRefresh: refresh,
        onRetry: () => unawaited(loadNetworks()),
        onPreviousPage: loadPreviousPage,
        onNextPage: loadNextPage,
        onColumnVisibilityChanged: toggleColumnVisibility,
        onColumnsReordered: commitGridColumnLayout,
        onNetworkCellTap: handleNetworkCellTap,
        onOpenNetwork: (network) => unawaited(openNetwork(network)),
        onBack: backToDirectory,
        onOpenTrash: openTrash,
        onExitTrash: exitTrash,
        onRestoreNetwork: (network) => unawaited(restoreNetwork(network)),
        onDetailTabChanged: (value) => unawaited(selectTab(value)),
        onRetryRelationships: () => unawaited(loadRelationships()),
        onRetryAgreements: () => unawaited(loadAgreements()),
        onRetryEvents: () => unawaited(loadEvents()),
        onSelectRelationship: (relationship) =>
            unawaited(selectRelationship(relationship)),
        onLoadMoreRelationships: () =>
            unawaited(loadMoreRelationships()),
        onHistoryTabChanged: selectHistoryTab,
        onLoadMoreAgreements: () => unawaited(loadMoreAgreements()),
        onLoadMoreEvents: () => unawaited(loadMoreEvents()),
        onNetworkStatusRequested: (network, status, reason) =>
            unawaited(updateNetworkStatus(network, status, reason)),
        onNetworkEditRequested: (network, fields) =>
            unawaited(updateNetwork(network, fields)),
        onNetworkDeleteRequested: (network) =>
            unawaited(deleteNetwork(network)),
        onMembersSearchChanged: onMembersSearchChanged,
        onMembersStatusChanged: onMembersStatusChanged,
        onMembersRefresh: refreshMembers,
        onMembersRetry: () => unawaited(loadMembers()),
        onMembersNextPage: loadNextMembersPage,
        onMembersPreviousPage: loadPreviousMembersPage,
        onAddMember: (phone, roleId, status) =>
            unawaited(addMember(phone, roleId, status)),
        onChangeMemberRole: (member, roleId, reason) =>
            unawaited(updateMemberRole(member, roleId, reason)),
        onChangeMemberStatus: (member, status, reason) =>
            unawaited(updateMemberStatus(member, status, reason)),
        onRemoveMember: (member, reason) =>
            unawaited(removeMember(member, reason)),
      );

  late final PlatformNetworkDirectoryGridSource gridSource =
      PlatformNetworkDirectoryGridSource();

  void toggleColumnVisibility(String name) {
    final columns = gridSource.columns;
    final index = columns.indexWhere((column) => column.name == name);
    if (index < 0 || name == 'network' || name == 'actions') return;

    final target = columns[index];
    final visibleCount = columns.where((column) => column.visible).length;
    if (target.visible && visibleCount <= 1) return;

    gridSource.updateColumns([
      for (final column in columns)
        if (column.name == name)
          column.copyWith(visible: !column.visible)
        else
          column,
    ]);
    gridSource.commitColumnLayout();
  }

  void commitGridColumnLayout() => gridSource.commitColumnLayout();

  void onGridSelectionChanged(
    List<PlatformNetworkDirectoryEntity> selected,
    List<PlatformNetworkDirectoryEntity> deselected,
  ) {
    final removedIds = deselected.map((network) => network.id).toSet();
    selectedNetworks.removeWhere((network) => removedIds.contains(network.id));
    final selectedIds = selectedNetworks.map((network) => network.id).toSet();
    for (final network in selected) {
      if (selectedIds.add(network.id)) selectedNetworks.add(network);
    }
  }

  void clearSelectedNetworks() => selectedNetworks.clear();

  List<NetworkStatus> get commonBulkStatusTransitions {
    if (selectedNetworks.isEmpty || !canChangeNetworkStatus || isTrashView.value) {
      return const [];
    }
    return NetworkStatus.values.where((target) {
      if (!target.isKnown) return false;
      return selectedNetworks.every(
        (network) => statusTransitionsFor(network.status).contains(target),
      );
    }).toList(growable: false);
  }

  Future<void> bulkUpdateSelectedNetworkStatus(
    NetworkStatus target,
    String reason,
  ) async {
    final useCase = _manageNetwork;
    final selected = selectedNetworks.toList(growable: false);
    if (useCase == null ||
        !canChangeNetworkStatus ||
        selected.isEmpty ||
        isTrashView.value ||
        reason.trim().length < 3 ||
        !selected.every(
          (network) => statusTransitionsFor(network.status).contains(target),
        ) ||
        isProcessingManagement.value) {
      return;
    }
    final ids = selected.map((network) => network.id).toList(growable: false);
    await _runManagementOperation(() async {
      final result = await useCase.bulkSetNetworkStatus(
        networkIds: ids,
        status: target.wireValue,
        reason: reason.trim(),
      );
      selectedNetworks.clear();
      membersOperationMessage.value = result.message;
      await loadNetworks(cursor: _currentCursor);
    });
  }

  Future<void> bulkDeleteSelectedNetworks() async {
    final useCase = _manageNetwork;
    final selected = selectedNetworks.toList(growable: false);
    if (useCase == null ||
        !canDeleteNetwork ||
        isTrashView.value ||
        selected.isEmpty ||
        isProcessingManagement.value) {
      return;
    }
    final ids = selected.map((network) => network.id).toList(growable: false);
    await _runManagementOperation(() async {
      final result = await useCase.bulkDeleteNetworks(ids);
      selectedNetworks.clear();
      membersOperationMessage.value = result.message;
      await loadNetworks(cursor: _currentCursor);
      if (networks.isEmpty && _currentCursor != null) {
        await loadNetworks();
      }
    });
  }

  Future<void> bulkRestoreSelectedNetworks() async {
    final useCase = _manageNetwork;
    final selected = selectedNetworks.toList(growable: false);
    if (useCase == null ||
        !canRestoreNetwork ||
        !isTrashView.value ||
        selected.isEmpty ||
        isProcessingManagement.value) {
      return;
    }
    final ids = selected.map((network) => network.id).toList(growable: false);
    await _runManagementOperation(() async {
      final result = await useCase.bulkRestoreNetworks(ids);
      selectedNetworks.clear();
      membersOperationMessage.value = result.message;
      await loadTrashedNetworks(cursor: _currentCursor);
      if (networks.isEmpty && _currentCursor != null) {
        await loadTrashedNetworks();
      }
    });
  }

  void onGridSortRequested(
    SortColumnDetails? next,
    SortColumnDetails? previous,
  ) {
    final updatedSorts = PlatformNetworkGridQueryMapper.updateSorts(
      current: _sorts,
      next: next,
      previous: previous,
    );
    _sorts
      ..clear()
      ..addAll(updatedSorts);
    _reloadFromFirstPage();
  }

  void onGridFilterRequested(DataGridFilterChangeDetails details) {
    final updatedFilters =
        PlatformNetworkGridQueryMapper.replaceColumnFilters(
          current: _columnFilters,
          details: details,
        );
    _columnFilters
      ..clear()
      ..addAll(updatedFilters);
    _reloadFromFirstPage();
  }

  void _reloadFromFirstPage() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
    _currentCursor = null;
    nextCursor.value = null;
    previousCursor.value = null;
    selectedNetworks.clear();
    _requestGeneration++;
    isLoading.value = true;
    errorMessage.value = null;
    unawaited(
      isTrashView.value ? loadTrashedNetworks() : loadNetworks(),
    );
  }

  Future<void> loadNetworks({String? cursor}) async {
    if (isTrashView.value) return loadTrashedNetworks(cursor: cursor);
    if (!canViewNetworks || isClosed) return;
    if (cursor == null) {
      nextCursor.value = null;
      previousCursor.value = null;
    }
    final generation = ++_requestGeneration;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final page = await _getNetworks.execute(
        cursor: cursor,
        search: search.value.trim().isEmpty ? null : search.value.trim(),
        status: status.value,
        columnFilters: List.unmodifiable(_columnFilters),
        sorts: List.unmodifiable(_sorts),
      );
      if (isClosed || generation != _requestGeneration) return;
      networks.assignAll(page.items);
      gridSource.replaceRows(page.items);
      nextCursor.value = page.nextCursor;
      previousCursor.value = page.previousCursor;
      _currentCursor = cursor;
    } catch (error) {
      if (!isClosed && generation == _requestGeneration) {
        errorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل دليل الشبكات.',
        );
      }
    } finally {
      if (!isClosed && generation == _requestGeneration) {
        isLoading.value = false;
      }
    }
  }

  @override
  Future<void> refresh() async {
    if (isLoading.value || isClosed) return;
    if (isTrashView.value) {
      await loadTrashedNetworks(cursor: _currentCursor);
    } else {
      await loadNetworks(cursor: _currentCursor);
    }
  }

  void openTrash() {
    if (!canViewTrash || isLoading.value) return;
    isTrashView.value = true;
    selectedNetworks.clear();
    status.value = null;
    _currentCursor = null;
    networks.clear();
    gridSource.replaceRows(const []);
    errorMessage.value = null;
    _requestGeneration++;
    unawaited(loadTrashedNetworks());
  }

  void exitTrash() {
    if (!isTrashView.value) return;
    isTrashView.value = false;
    selectedNetworks.clear();
    _currentCursor = null;
    networks.clear();
    gridSource.replaceRows(const []);
    errorMessage.value = null;
    _requestGeneration++;
    unawaited(loadNetworks());
  }

  Future<void> loadTrashedNetworks({String? cursor}) async {
    final useCase = _manageNetwork;
    if (!canViewTrash || useCase == null || isClosed) return;
    if (cursor == null) {
      nextCursor.value = null;
      previousCursor.value = null;
    }
    final generation = ++_requestGeneration;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final page = await useCase.getTrashedNetworks(
        cursor: cursor,
        search: search.value.trim().isEmpty ? null : search.value.trim(),
        columnFilters: List.unmodifiable(_columnFilters),
        sorts: List.unmodifiable(_sorts),
      );
      if (isClosed || generation != _requestGeneration || !isTrashView.value) {
        return;
      }
      networks.assignAll(page.items);
      gridSource.replaceRows(page.items);
      nextCursor.value = page.nextCursor;
      previousCursor.value = page.previousCursor;
      _currentCursor = cursor;
    } catch (error) {
      if (!isClosed && generation == _requestGeneration) {
        errorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل سلة الشبكات المحذوفة.',
        );
      }
    } finally {
      if (!isClosed && generation == _requestGeneration) {
        isLoading.value = false;
      }
    }
  }

  Future<void> restoreNetwork(PlatformNetworkDirectoryEntity network) async {
    final useCase = _manageNetwork;
    if (useCase == null || !canRestoreNetwork || isProcessingManagement.value) {
      return;
    }
    await _runManagementOperation(() async {
      final result = await useCase.restoreNetwork(network.id);
      networks.removeWhere((item) => item.id == network.id);
      gridSource.replaceRows(networks);
      membersOperationMessage.value = result.message;
      await loadTrashedNetworks(cursor: _currentCursor);
      if (networks.isEmpty && _currentCursor != null) {
        await loadTrashedNetworks();
      }
    });
  }

  void clearFilters() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
    search.value = '';
    searchInput.value = TextEditingValue.empty;
    searchController.clear();
    status.value = null;
    _columnFilters.clear();
    _sorts.clear();
    selectedNetworks.clear();
    nextCursor.value = null;
    previousCursor.value = null;
    _currentCursor = null;
    _requestGeneration++;
    errorMessage.value = null;
    isLoading.value = true;
    unawaited(loadNetworks());
  }

  void onGridSearchChanged(String value) {
    onSearchChanged(
      TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      ),
    );
  }

  void onSearchChanged(TextEditingValue value) {
    searchInput.value = value;
    if (search.value == value.text) return;

    search.value = value.text;
    selectedNetworks.clear();
    errorMessage.value = null;
    isLoading.value = true;
    nextCursor.value = null;
    previousCursor.value = null;
    _currentCursor = null;
    _requestGeneration++;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      AppMotion.searchDebounce,
      () => unawaited(loadNetworks()),
    );
  }

  void handleNetworkCellTap(DataGridCellTapDetails details) {
    // The direct-management cell contains interactive popover triggers.
    // Do not let the grid's row-navigation handler consume those taps.
    if (details.column.columnName == 'actions') return;

    final visibleRowIndex = details.rowColumnIndex.rowIndex - 1;
    final visibleRows = gridSource.effectiveRows;
    if (visibleRowIndex < 0 || visibleRowIndex >= visibleRows.length) return;

    // Syncfusion reports the displayed row index, which may differ from the
    // source order after local sorting or filtering.
    final network = gridSource.itemForRow(visibleRows[visibleRowIndex]);
    if (network != null) unawaited(openNetwork(network));
  }

  void selectHistoryTab(int index) {
    switch (index) {
      case 0:
        unawaited(selectTab(PlatformNetworkDetailTab.agreements));
        return;
      case 1:
        unawaited(selectTab(PlatformNetworkDetailTab.events));
        return;
      default:
        return;
    }
  }

  Future<void> loadMoreRelationships() async {
    final cursor = relationshipsNextCursor.value;
    if (cursor != null) await loadRelationships(cursor: cursor);
  }

  Future<void> loadMoreAgreements() async {
    final cursor = agreementsNextCursor.value;
    if (cursor != null) await loadAgreements(cursor: cursor);
  }

  Future<void> loadMoreEvents() async {
    final cursor = eventsNextCursor.value;
    if (cursor != null) await loadEvents(cursor: cursor);
  }

  void onStatusChanged(String? value) {
    if (status.value == value) return;

    status.value = value;
    selectedNetworks.clear();
    nextCursor.value = null;
    previousCursor.value = null;
    _currentCursor = null;
    _requestGeneration++;
    errorMessage.value = null;
    _searchDebounce?.cancel();
    _searchDebounce = null;
    isLoading.value = true;
    unawaited(loadNetworks());
  }

  Future<void> loadNextPage() async {
    final cursor = nextCursor.value;
    if (cursor != null) await loadNetworks(cursor: cursor);
  }

  Future<void> loadPreviousPage() async {
    final cursor = previousCursor.value;
    if (cursor != null) await loadNetworks(cursor: cursor);
  }

  Future<void> openNetwork(PlatformNetworkDirectoryEntity network) async {
    _relationshipsRequestGeneration++;
    _agreementsRequestGeneration++;
    _eventsRequestGeneration++;
    isLoadingRelationships.value = false;
    isLoadingAgreements.value = false;
    isLoadingEvents.value = false;
    selectedNetwork.value = network;
    selectedRelationship.value = null;
    relationships.clear();
    agreements.clear();
    events.clear();
    relationshipsNextCursor.value = null;
    agreementsNextCursor.value = null;
    eventsNextCursor.value = null;
    tab.value = PlatformNetworkDetailTab.overview;
    detailErrorMessage.value = null;
    section.value = PlatformNetworkDirectorySection.details;
    await Future.wait([
      loadRelationships(),
      if (canViewNetworkMembers) loadMembers(),
      if (canViewNetworkMembers) loadAssignableRoles(),
    ]);
  }

  void backToDirectory() {
    _relationshipsRequestGeneration++;
    _agreementsRequestGeneration++;
    _eventsRequestGeneration++;
    isLoadingRelationships.value = false;
    isLoadingAgreements.value = false;
    isLoadingEvents.value = false;
    section.value = PlatformNetworkDirectorySection.directory;
    selectedNetwork.value = null;
    selectedRelationship.value = null;
    _clearMembers();
  }

  Future<void> selectTab(PlatformNetworkDetailTab value) async {
    tab.value = value;
    switch (value) {
      case PlatformNetworkDetailTab.overview:
        break;
      case PlatformNetworkDetailTab.relationships:
        if (relationships.isEmpty) await loadRelationships();
        break;
      case PlatformNetworkDetailTab.agreements:
        if (canViewAgreements && selectedRelationship.value != null) {
          await loadAgreements();
        }
        break;
      case PlatformNetworkDetailTab.events:
        if (canViewEvents && selectedRelationship.value != null) {
          await loadEvents();
        }
        break;
      case PlatformNetworkDetailTab.members:
        if (canViewNetworkMembers && members.isEmpty) {
          await loadMembers();
        }
        break;
    }
  }

  Future<void> loadRelationships({String? cursor}) async {
    final network = selectedNetwork.value;
    if (network == null || isLoadingRelationships.value) return;
    final generation = ++_relationshipsRequestGeneration;
    isLoadingRelationships.value = true;
    detailErrorMessage.value = null;
    try {
      final page = await _getRelationships.execute(
        networkId: network.id,
        cursor: cursor,
      );
      if (isClosed ||
          generation != _relationshipsRequestGeneration ||
          selectedNetwork.value?.id != network.id) {
        return;
      }
      if (cursor == null) {
        relationships.assignAll(page.items);
      } else {
        relationships.addAll(page.items);
      }
      relationshipsNextCursor.value = page.nextCursor;
    } catch (error) {
      if (!isClosed && generation == _relationshipsRequestGeneration) {
        detailErrorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل نقاط البيع المرتبطة.',
        );
      }
    } finally {
      if (!isClosed && generation == _relationshipsRequestGeneration) {
        isLoadingRelationships.value = false;
      }
    }
  }

  Future<void> selectRelationship(
    PlatformNetworkRelationshipEntity relationship,
  ) async {
    _agreementsRequestGeneration++;
    _eventsRequestGeneration++;
    isLoadingAgreements.value = false;
    isLoadingEvents.value = false;
    selectedRelationship.value = relationship;
    agreements.clear();
    events.clear();
    agreementsNextCursor.value = null;
    eventsNextCursor.value = null;

    if (canViewAgreements) {
      tab.value = PlatformNetworkDetailTab.agreements;
      await loadAgreements();
    } else if (canViewEvents) {
      tab.value = PlatformNetworkDetailTab.events;
      await loadEvents();
    }
  }

  Future<void> loadAgreements({String? cursor}) async {
    final relationship = selectedRelationship.value;
    if (relationship == null || !canViewAgreements || isLoadingAgreements.value) {
      return;
    }
    final generation = ++_agreementsRequestGeneration;
    isLoadingAgreements.value = true;
    detailErrorMessage.value = null;
    try {
      final page = await _getAgreements.execute(
        relationshipId: relationship.id,
        cursor: cursor,
      );
      if (isClosed ||
          generation != _agreementsRequestGeneration ||
          selectedRelationship.value?.id != relationship.id) {
        return;
      }
      if (cursor == null) {
        agreements.assignAll(page.items);
      } else {
        agreements.addAll(page.items);
      }
      agreementsNextCursor.value = page.nextCursor;
    } catch (error) {
      if (!isClosed && generation == _agreementsRequestGeneration) {
        detailErrorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل اتفاقيات العلاقة.',
        );
      }
    } finally {
      if (!isClosed && generation == _agreementsRequestGeneration) {
        isLoadingAgreements.value = false;
      }
    }
  }

  Future<void> loadEvents({String? cursor}) async {
    final relationship = selectedRelationship.value;
    if (relationship == null || !canViewEvents || isLoadingEvents.value) {
      return;
    }
    final generation = ++_eventsRequestGeneration;
    isLoadingEvents.value = true;
    detailErrorMessage.value = null;
    try {
      final page = await _getEvents.execute(
        relationshipId: relationship.id,
        cursor: cursor,
      );
      if (isClosed ||
          generation != _eventsRequestGeneration ||
          selectedRelationship.value?.id != relationship.id) {
        return;
      }
      if (cursor == null) {
        events.assignAll(page.items);
      } else {
        events.addAll(page.items);
      }
      eventsNextCursor.value = page.nextCursor;
    } catch (error) {
      if (!isClosed && generation == _eventsRequestGeneration) {
        detailErrorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل سجل أحداث العلاقة.',
        );
      }
    } finally {
      if (!isClosed && generation == _eventsRequestGeneration) {
        isLoadingEvents.value = false;
      }
    }
  }


  Future<void> loadMembers({String? cursor}) async {
    final network = selectedNetwork.value;
    final useCase = _manageNetwork;
    if (network == null || useCase == null || !canViewNetworkMembers) return;
    final generation = ++_membersRequestGeneration;
    isLoadingMembers.value = true;
    membersErrorMessage.value = null;
    try {
      final page = await useCase.getMembers(
        networkId: network.id,
        cursor: cursor,
        search: membersSearch.value.trim().isEmpty
            ? null
            : membersSearch.value.trim(),
        status: membersStatusFilter.value,
      );
      if (isClosed ||
          generation != _membersRequestGeneration ||
          selectedNetwork.value?.id != network.id) {
        return;
      }
      members.assignAll(page.items);
      membersNextCursor.value = page.nextCursor;
      membersPreviousCursor.value = page.previousCursor;
      membersTotal.value = page.total;
      membersActive.value = page.active;
      membersSuspended.value = page.suspended;
      membersInvited.value = page.invited;
      _membersCurrentCursor = cursor;
    } catch (error) {
      if (!isClosed && generation == _membersRequestGeneration) {
        membersErrorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل مستخدمي الشبكة.',
        );
      }
    } finally {
      if (!isClosed && generation == _membersRequestGeneration) {
        isLoadingMembers.value = false;
      }
    }
  }

  Future<void> loadAssignableRoles() async {
    final network = selectedNetwork.value;
    final useCase = _manageNetwork;
    if (network == null || useCase == null || !canViewNetworkMembers) return;
    isLoadingMemberRoles.value = true;
    try {
      final roles = await useCase.getAssignableRoles(network.id);
      if (isClosed || selectedNetwork.value?.id != network.id) return;
      assignableRoles.assignAll(roles);
    } catch (error) {
      if (!isClosed) {
        membersOperationError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل الأدوار القابلة للإسناد.',
        );
      }
    } finally {
      if (!isClosed) isLoadingMemberRoles.value = false;
    }
  }

  void onMembersSearchChanged(String value) {
    membersSearch.value = value;
    membersNextCursor.value = null;
    membersPreviousCursor.value = null;
    _membersCurrentCursor = null;
    _membersRequestGeneration++;
    _membersSearchDebounce?.cancel();
    _membersSearchDebounce = Timer(
      AppMotion.searchDebounce,
      () => unawaited(loadMembers()),
    );
  }

  void onMembersStatusChanged(String? value) {
    if (membersStatusFilter.value == value) return;
    membersStatusFilter.value = value;
    membersNextCursor.value = null;
    membersPreviousCursor.value = null;
    _membersCurrentCursor = null;
    _membersRequestGeneration++;
    _membersSearchDebounce?.cancel();
    _membersSearchDebounce = null;
    unawaited(loadMembers());
  }

  Future<void> refreshMembers() async {
    if (isLoadingMembers.value) return;
    await loadMembers(cursor: _membersCurrentCursor);
  }

  Future<void> loadNextMembersPage() async {
    final cursor = membersNextCursor.value;
    if (cursor == null || isLoadingMembers.value) return;
    await loadMembers(cursor: cursor);
  }

  Future<void> loadPreviousMembersPage() async {
    final cursor = membersPreviousCursor.value;
    if (cursor == null || isLoadingMembers.value) return;
    await loadMembers(cursor: cursor);
  }

  Future<void> updateNetworkStatus(
    PlatformNetworkDirectoryEntity network,
    NetworkStatus target,
    String reason,
  ) async {
    final useCase = _manageNetwork;
    if (useCase == null ||
        !canChangeNetworkStatus ||
        reason.trim().length < 3 ||
        statusTransitionsFor(network.status).contains(target) == false ||
        isProcessingManagement.value) {
      return;
    }
    await _runManagementOperation(() async {
      final result = await useCase.updateNetworkStatus(
        networkId: network.id,
        status: target.wireValue,
        reason: reason.trim(),
      );
      _replaceNetwork(result.data!);
      membersOperationMessage.value = result.message;
    });
  }

  Future<void> updateNetwork(
    PlatformNetworkDirectoryEntity network,
    Map<String, dynamic> fields,
  ) async {
    final useCase = _manageNetwork;
    if (useCase == null || !canEditNetwork || isProcessingManagement.value) return;
    await _runManagementOperation(() async {
      final result = await useCase.updateNetwork(
        networkId: network.id,
        fields: fields,
      );
      _replaceNetwork(result.data!);
      membersOperationMessage.value = result.message;
    });
  }

  Future<void> deleteNetwork(PlatformNetworkDirectoryEntity network) async {
    final useCase = _manageNetwork;
    if (useCase == null || !canDeleteNetwork || isProcessingManagement.value) return;
    await _runManagementOperation(() async {
      final result = await useCase.deleteNetwork(network.id);
      networks.removeWhere((item) => item.id == network.id);
      gridSource.replaceRows(networks);
      if (selectedNetwork.value?.id == network.id) {
        backToDirectory();
      }
      membersOperationMessage.value = result.message;
    });
  }

  Future<void> addMember(String phoneNumber, int roleId, String status) async {
    final network = selectedNetwork.value;
    final useCase = _manageNetwork;
    if (network == null ||
        useCase == null ||
        !canAddNetworkMembers ||
        phoneNumber.trim().isEmpty ||
        roleId <= 0 ||
        isProcessingManagement.value) {
      return;
    }
    await _runManagementOperation(() async {
      final result = await useCase.addMember(
        networkId: network.id,
        phoneNumber: phoneNumber.trim(),
        roleId: roleId,
        status: status,
      );
      membersOperationMessage.value = result.message;
      await loadMembers();
    });
  }

  Future<void> updateMemberRole(
    PlatformNetworkMemberEntity member,
    int roleId,
    String reason,
  ) async {
    final network = selectedNetwork.value;
    final useCase = _manageNetwork;
    if (network == null ||
        useCase == null ||
        !canChangeMemberRoles ||
        member.isOwner ||
        roleId <= 0 ||
        reason.trim().length < 3 ||
        isProcessingManagement.value) {
      return;
    }
    await _runManagementOperation(() async {
      final result = await useCase.updateMemberRole(
        networkId: network.id,
        userId: member.userId,
        roleId: roleId,
        reason: reason.trim(),
      );
      membersOperationMessage.value = result.message;
      await loadMembers(cursor: _membersCurrentCursor);
    });
  }

  Future<void> updateMemberStatus(
    PlatformNetworkMemberEntity member,
    String status,
    String reason,
  ) async {
    final network = selectedNetwork.value;
    final useCase = _manageNetwork;
    if (network == null ||
        useCase == null ||
        !canChangeMemberStatus ||
        member.isOwner ||
        reason.trim().length < 3 ||
        isProcessingManagement.value) {
      return;
    }
    await _runManagementOperation(() async {
      final result = await useCase.updateMemberStatus(
        networkId: network.id,
        userId: member.userId,
        status: status,
        reason: reason.trim(),
      );
      membersOperationMessage.value = result.message;
      await loadMembers(cursor: _membersCurrentCursor);
    });
  }

  Future<void> removeMember(
    PlatformNetworkMemberEntity member,
    String reason,
  ) async {
    final network = selectedNetwork.value;
    final useCase = _manageNetwork;
    if (network == null ||
        useCase == null ||
        !canRemoveNetworkMembers ||
        member.isOwner ||
        reason.trim().length < 3 ||
        isProcessingManagement.value) {
      return;
    }
    await _runManagementOperation(() async {
      final result = await useCase.removeMember(
        networkId: network.id,
        userId: member.userId,
        reason: reason.trim(),
      );
      membersOperationMessage.value = result.message;
      await loadMembers(cursor: _membersCurrentCursor);
    });
  }

  Future<void> _runManagementOperation(Future<void> Function() operation) async {
    try {
      isProcessingManagement.value = true;
      membersOperationError.value = null;
      membersOperationMessage.value = null;
      await operation();
    } catch (error) {
      if (!isClosed) {
        membersOperationError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تنفيذ العملية الإدارية.',
        );
      }
    } finally {
      if (!isClosed) isProcessingManagement.value = false;
    }
  }

  void _replaceNetwork(PlatformNetworkDirectoryEntity updated) {
    final index = networks.indexWhere((item) => item.id == updated.id);
    if (index >= 0) networks[index] = updated;
    gridSource.replaceRows(networks);
    if (selectedNetwork.value?.id == updated.id) {
      selectedNetwork.value = updated;
    }
  }

  void _clearMembers() {
    _membersRequestGeneration++;
    _membersSearchDebounce?.cancel();
    _membersSearchDebounce = null;
    members.clear();
    assignableRoles.clear();
    membersNextCursor.value = null;
    membersPreviousCursor.value = null;
    membersErrorMessage.value = null;
    membersOperationMessage.value = null;
    membersOperationError.value = null;
    membersSearch.value = '';
    membersStatusFilter.value = null;
    membersTotal.value = 0;
    membersActive.value = 0;
    membersSuspended.value = 0;
    membersInvited.value = 0;
    _membersCurrentCursor = null;
    isLoadingMembers.value = false;
    isLoadingMemberRoles.value = false;
  }

  @override
  void onInit() {
    super.onInit();
    if (canViewNetworks) unawaited(loadNetworks());
  }

  @override
  void onClose() {
    _requestGeneration++;
    _relationshipsRequestGeneration++;
    _agreementsRequestGeneration++;
    _eventsRequestGeneration++;
    _searchDebounce?.cancel();
    _membersRequestGeneration++;
    _membersSearchDebounce?.cancel();
    searchController.dispose();
    gridSource.disposeColumnLayoutNotifier();
    statusFilterScrollController.dispose();
    membersStatusScrollController.dispose();
    super.onClose();
  }
}
