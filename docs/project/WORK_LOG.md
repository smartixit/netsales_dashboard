# Platform networks redesign work log

## Scope

This milestone rebuilds the platform Network Directory and Network Review experiences inside the Windows platform dashboard. It does not change the dashboard shell, mobile application, API repository, database schema, or API contracts.

## Directory experience

- Executive directory header with current-page indicators, clear server-side search/status filters, explicit refresh and cursor navigation.
- Network dossier presenting the registered identity, owner, contact details, geography, registration date, and decision metadata returned by `NetworkResource`.
- Responsive POS relationship explorer with selected relationship context.
- Agreement and relationship-event history, gated by the platform permissions already enforced in the client and server.
- Central enum presentation, status badges, typography, spacing, gradients, elevation, and cached-image components.

Counts labelled as page counts are intentionally calculated from the current cursor page. The directory endpoint does not provide an authoritative all-networks aggregate in this contract, so the UI does not present page counts as platform totals.

## Review experience

- Resizable desktop review workbench with a searchable cursor-paginated pending queue and a dedicated network dossier.
- Registration and decision timelines show server-returned timestamps and rejection reasons.
- Approval confirmation describes the actual approval side effects. It explicitly distinguishes network activation from subscription/trial creation.
- Rejection requires a reason in the API's accepted length range and communicates that it is stored with the decision.
- Existing Billing subscription/trial workflows remain delegated to their current Billing controller and coordinator after approval; this milestone does not duplicate billing logic.
- Detail selection clears the previous dossier while the new request is pending, and controller generation guards prevent stale requests from replacing the most recently selected network.

## Capability boundary discovered in the current API

This dashboard milestone only exposes operations the current platform API and permission policy actually support: view/search/filter networks, inspect network dossiers and permitted relationship history, review pending registrations, approve, and reject.

The current platform permission matrix and tenant policies do not authorize platform-wide network create/edit/delete/restore/force-delete or a suspend/ban command. Those actions are deliberately not drawn as active controls and no client-side permission bypass is introduced. Adding them requires an explicit API authorization/policy and lifecycle contract change in a separate backend milestone.

## Verification

- Added/updated model and controller tests for decision metadata mapping, filter reset, latest-detail selection, and stale response protection.
- Flutter analyze, widget tests, Windows build, and interactive visual QA must be confirmed by repository CI and a Windows-capable run. They have not been executed from the authoring environment for this milestone.
- No claim is made that the redesign has been visually rendered or runtime-validated before those checks complete.

## Platform Network Control Plane extension

- Added a platform-only network management API dependency tracked in `smartixit/netsales_api#64`; the dashboard does not call tenant-scoped mutation routes.
- The directory grid now exposes an enum-driven status action menu, network profile editing, soft deletion, and a dedicated recycle-bin view with restore-only actions.
- The network dossier now has permission-aware sections for overview, POS relationships, agreements, events, and network members.
- Member administration supports cursor-paginated browsing, search/status filters, adding existing users by phone, assigning only permitted operational roles, role changes, membership suspension/reactivation, and membership removal with required audit reasons.
- The account status badge is deliberately separate from membership status. This interface does not silently perform global account/device bans.
- Network status transition policy: ACTIVE -> INACTIVE/BANNED; INACTIVE -> ACTIVE/BANNED; BANNED -> INACTIVE. Removing a ban does not reactivate the network.
- Restore returns the soft-deleted network to the active directory without changing its stored operational status.
- Permission checks remain capability-specific; platform-wide write actions are restricted to the SUPER_ADMIN capability set. Support agents do not receive central network lifecycle or membership management permissions.
- Validation note: the last complete Dashboard Quality Gate available before the latest UI changes passed analysis and Windows compilation but exposed four existing Sidebar/Topbar widget-test failures. The current head requires a fresh full gate and Windows UI walkthrough; do not mark this PR ready until both are verified.

