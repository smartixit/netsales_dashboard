import 'package:forui/forui.dart' as f;

export 'package:forui/forui.dart';

/// NetSales component façade for the pinned Forui 0.27.7 API.
///
/// The aliases point directly to Forui implementations. They intentionally
/// preserve upstream constructors, styles, controllers, variants, accessibility
/// options, animation and layout behavior without wrapping or truncating them.

// Foundation, semantics and overlays
typedef ForuiAnimatedModalBarrier = f.FAnimatedModalBarrier;
typedef ForuiModalBarrier = f.FModalBarrier;
typedef ForuiCollapsible = f.FCollapsible;
typedef ForuiFocusedOutline = f.FFocusedOutline;
typedef ForuiTappable = f.FTappable;
typedef ForuiTappableGroup = f.FTappableGroup;
typedef ForuiOverlay = f.FOverlay;
typedef ForuiOverlayControl = f.FOverlayControl;
typedef ForuiPointPortal = f.FPointPortal;
typedef ForuiPortal = f.FPortal;
typedef ForuiPortalConstraints = f.FPortalConstraints;
typedef ForuiPortalOverflow = f.FPortalOverflow;
typedef ForuiPortalSpacing = f.FPortalSpacing;
typedef ForuiPopoverControl = f.FPopoverControl;

// Layout and scaffolding
typedef ForuiDivider = f.FDivider;
typedef ForuiResizable = f.FResizable;
typedef ForuiResizableRegion = f.FResizableRegion;
typedef ForuiScaffold = f.FScaffold;

// Form controls
typedef ForuiAutocomplete<T> = f.FAutocomplete<T>;
typedef ForuiButton = f.FButton;
typedef ForuiCheckbox = f.FCheckbox;
typedef ForuiDateField = f.FDateField;
typedef ForuiDateTimePicker = f.FDateTimePicker;
typedef ForuiLabel = f.FLabel;
typedef ForuiOtpField = f.FOtpField;
typedef ForuiOtpFieldControl = f.FOtpFieldControl;
typedef ForuiOtpFieldStyle = f.FOtpFieldStyle;
typedef ForuiPicker = f.FPicker;
typedef ForuiRadio = f.FRadio;
typedef ForuiSlider = f.FSlider;
typedef ForuiSwitch = f.FSwitch;
typedef ForuiTextField = f.FTextField;
typedef ForuiTextFieldControl = f.FTextFieldControl;
typedef ForuiTextFormField = f.FTextFormField;
typedef ForuiTimeField = f.FTimeField;
typedef ForuiTimePicker = f.FTimePicker;

// Select, multi-select and selection groups
typedef ForuiSelect<T> = f.FSelect<T>;
typedef ForuiMultiSelect<T> = f.FMultiSelect<T>;
typedef ForuiSelectControl<T> = f.FSelectControl<T>;
typedef ForuiSelectController<T> = f.FSelectController<T>;
typedef ForuiMultiValueControl<T> = f.FMultiValueControl<T>;
typedef ForuiSelectSection<T> = f.FSelectSection<T>;
typedef ForuiSelectItem<T> = f.FSelectItem<T>;
typedef ForuiSelectGroup<T> = f.FSelectGroup<T>;
typedef ForuiSelectGroupItemData<T> = f.FSelectGroupItemData<T>;
typedef ForuiSelectGroupItemMixin<T> = f.FSelectGroupItemMixin<T>;
typedef ForuiSelectMenuTile<T> = f.FSelectMenuTile<T>;
typedef ForuiSelectTile<T> = f.FSelectTile<T>;
typedef ForuiSelectTileGroup<T> = f.FSelectTileGroup<T>;
typedef ForuiMultiSelectTag = f.FMultiSelectTag;
typedef ForuiSelectStyle = f.FSelectStyle;
typedef ForuiMultiSelectStyle = f.FMultiSelectStyle;
typedef ForuiMultiSelectFieldStyle = f.FMultiSelectFieldStyle;
typedef ForuiSelectSectionStyle = f.FSelectSectionStyle;
typedef ForuiSelectMenuTileStyle = f.FSelectMenuTileStyle;
typedef ForuiSelectContentStyle = f.FSelectContentStyle;

// Data presentation
typedef ForuiAccordion = f.FAccordion;
typedef ForuiAccordionControl = f.FAccordionControl;
typedef ForuiAccordionItem = f.FAccordionItem;
typedef ForuiAvatar = f.FAvatar;
typedef ForuiBadge = f.FBadge;
typedef ForuiCalendar = f.FCalendar;
typedef ForuiCard = f.FCard;
typedef ForuiItem = f.FItem;
typedef ForuiItemGroup = f.FItemGroup;
typedef ForuiLineCalendar = f.FLineCalendar;
typedef ForuiTile = f.FTile;
typedef ForuiTileGroup = f.FTileGroup;
typedef ForuiTileStyle = f.FTileStyle;
typedef ForuiTileGroupStyle = f.FTileGroupStyle;

// Navigation
typedef ForuiBottomNavigationBar = f.FBottomNavigationBar;
typedef ForuiBottomNavigationBarItem = f.FBottomNavigationBarItem;
typedef ForuiBreadcrumb = f.FBreadcrumb;
typedef ForuiHeader = f.FHeader;
typedef ForuiPagination = f.FPagination;
typedef ForuiSidebar = f.FSidebar;
typedef ForuiSidebarGroup = f.FSidebarGroup;
typedef ForuiSidebarItem = f.FSidebarItem;
typedef ForuiTabControl = f.FTabControl;
typedef ForuiTabEntry = f.FTabEntry;
typedef ForuiTabs = f.FTabs;

// Feedback and progress
typedef ForuiAlert = f.FAlert;
typedef ForuiCircularProgress = f.FCircularProgress;
typedef ForuiDeterminateProgress = f.FDeterminateProgress;
typedef ForuiProgress = f.FProgress;
typedef ForuiToast = f.FToast;
typedef ForuiToaster = f.FToaster;

// Dialogs, sheets and transient interaction
typedef ForuiContextMenu = f.FContextMenu;
typedef ForuiDialog = f.FDialog;
typedef ForuiModalSheetRoute<T> = f.FModalSheetRoute<T>;
typedef ForuiModalSheetStyle = f.FModalSheetStyle;
typedef ForuiModalSheetMotion = f.FModalSheetMotion;
typedef ForuiSheets = f.FSheets;
typedef ForuiPersistentSheetController = f.FPersistentSheetController;
typedef ForuiPersistentSheetStyle = f.FPersistentSheetStyle;
typedef ForuiPersistentSheetMotion = f.FPersistentSheetMotion;
typedef ForuiPopover = f.FPopover;
typedef ForuiPopoverMenu = f.FPopoverMenu;
typedef ForuiTooltip = f.FTooltip;
typedef ForuiTooltipGroup = f.FTooltipGroup;

// Theme primitives and variants
typedef ForuiAlertVariant = f.FAlertVariant;
typedef ForuiBadgeVariant = f.FBadgeVariant;
typedef ForuiButtonVariant = f.FButtonVariant;
typedef ForuiItemVariant = f.FItemVariant;
typedef ForuiTheme = f.FTheme;
typedef ForuiThemeData = f.FThemeData;
typedef ForuiColors = f.FColors;
typedef ForuiTypeface = f.FTypeface;
typedef ForuiTypography = f.FTypography;
typedef ForuiStyle = f.FStyle;
typedef ForuiBorderRadius = f.FBorderRadius;
typedef ForuiBreakpoints = f.FBreakpoints;
typedef ForuiLocalizations = f.FLocalizations;
