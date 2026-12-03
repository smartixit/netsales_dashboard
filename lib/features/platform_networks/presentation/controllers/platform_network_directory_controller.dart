import 'dart:async';

import 'package:flutter/services.dart' show TextEditingValue;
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
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_agreements_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_directory_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_events_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_relationships_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_history_item_view_data.dart';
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
    this._getEvents,
  );

  final GetPlatformNetworkDirectoryUseCase _getNetworks;
  final GetPlatformNetworkRelationshipsUseCase _getRelationships;
  final GetPlatformNetworkAgreementsUseCase _getAgreements;
  final GetPlatformNetworkEventsUseCase _getEvents;
  final PermissionService _permissionService = PermissionService.to;

  final Rx<PlatformNetworkDirectorySection> section =
      PlatformNetworkDirectorySection.directory.obs;
  final Rx<PlatformNetworkDetailTab> tab =
      PlatformNetworkDetailTab.overview.obs;
  final RxList<PlatformNetworkDirectoryEntity> networks =
      <PlatformNetworkDirectoryEntity>[].obs;
  final RxList<PlatformNetworkRelationshipEntity> relationships =
      <PlatformNetworkRelationshipEntity>[].obs;
  final RxList<PlatformNetworkAgreementEntity> agreements =
      <PlatformNetworkAgreementEntity>[].obs;
  final RxList<PlatformNetworkEventEntity> events =
      <PlatformNetworkEventEntity>[].obs;
  final Rxn<PlatformNetworkDirectoryEntity> selectedNetwork = Rxn();
  final Rxn<PlatformNetworkRelationshipEntity> selectedRelationship = Rxn();
  final RxString search = ''.obs;
  final Rx<TextEditingValue> searchInput = TextEditingValue.empty.obs;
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
        selectedNetwork: selectedNetwork.value,
        networkStatusPresentation: _selectedNetworkStatusPresentation,
        searchInput: searchInput.value,
        statusFilter: status.value,
        currentPageCount: currentPageCount,
        activeOnPage: activeOnPage,
        pendingOnPage: pendingOnPage,
        rejectedOnPage: rejectedOnPage,
        gridSource: gridSource,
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
      );

  PlatformNetworkDirectoryCallbacks get viewCallbacks =>
      PlatformNetworkDirectoryCallbacks(
        onSearchChanged: onSearchChanged,
        onStatusChanged: onStatusChanged,
        onClearFilters: clearFilters,
        onRefresh: refresh,
        onRetry: () => unawaited(loadNetworks()),
        onPreviousPage: loadPreviousPage,
        onNextPage: loadNextPage,
        onNetworkCellTap: handleNetworkCellTap,
        onOpenNetwork: (network) => unawaited(openNetwork(network)),
        onBack: backToDirectory,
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
      );

  late final PlatformNetworkDirectoryGridSource gridSource =
      PlatformNetworkDirectoryGridSource();

  Future<void> loadNetworks({String? cursor}) async {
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

  Future<void> refresh() async {
    if (isLoading.value || isClosed) return;
    await loadNetworks(cursor: _currentCursor);
  }

  void clearFilters() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
    search.value = '';
    searchInput.value = TextEditingValue.empty;
    status.value = null;
    nextCursor.value = null;
    previousCursor.value = null;
    _currentCursor = null;
    _requestGeneration++;
    unawaited(loadNetworks());
  }

  void onSearchChanged(TextEditingValue value) {
    searchInput.value = value;
    if (search.value == value.text) return;

    search.value = value.text;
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
    final dataRowIndex = details.rowColumnIndex.rowIndex - 1;
    if (dataRowIndex < 0 || dataRowIndex >= gridSource.rows.length) return;

    final network = gridSource.itemForRow(gridSource.rows[dataRowIndex]);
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
    nextCursor.value = null;
    previousCursor.value = null;
    _currentCursor = null;
    _requestGeneration++;
    _searchDebounce?.cancel();
    _searchDebounce = null;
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
    await loadRelationships();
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
    super.onClose();
  }
}
