import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' as f;

export 'package:forui/forui.dart';

/// NetSales' stable Forui entry point.
///
/// The aliases below preserve the complete upstream API for advanced use;
/// the concrete wrappers keep common component construction centralized
/// without reimplementing or truncating Forui behavior.

class ForuiButton extends f.FButton {
  ForuiButton({
    required super.onPress,
    super.variant,
    super.size,
    super.style,
    super.onDisabledPress,
    super.onLongPress,
    super.onDoubleTap,
    super.onSecondaryPress,
    super.onSecondaryLongPress,
    super.semanticsLabel,
    super.semanticsTooltip,
    super.autofocus,
    super.focusNode,
    super.onFocusChange,
    super.onHoverChange,
    super.onVariantChange,
    super.selected,
    super.shortcuts,
    super.actions,
    super.mainAxisSize,
    super.mainAxisAlignment,
    super.crossAxisAlignment,
    super.textBaseline,
    super.prefixBuilder,
    super.prefix,
    super.suffixBuilder,
    super.suffix,
    super.builder,
    super.child,
    super.key,
  });
}

class ForuiAlert extends f.FAlert {
  const ForuiAlert({
    required super.title,
    super.variant,
    super.style,
    super.liveRegion,
    super.clipBehavior,
    super.icon,
    super.subtitle,
    super.key,
  });
}

class ForuiCard extends f.FCard {
  const ForuiCard({
    super.style,
    super.clipBehavior,
    super.builder,
    super.child,
    super.key,
  });
}

class ForuiBadge extends f.FBadge {
  ForuiBadge({
    required super.child,
    super.variant,
    super.style,
    super.key,
  });

  const ForuiBadge.raw({
    required super.builder,
    super.variant,
    super.style,
    super.key,
  }) : super.raw();
}

class ForuiAvatar extends f.FAvatar {
  ForuiAvatar({
    required super.image,
    super.style,
    super.size,
    super.semanticsLabel,
    super.fallback,
    super.key,
  });

  ForuiAvatar.raw({
    super.child,
    super.style,
    super.size,
    super.key,
  }) : super.raw();
}

class ForuiItem extends f.FItem {
  ForuiItem({
    required super.title,
    super.variant,
    super.style,
    super.enabled,
    super.selected,
    super.semanticsLabel,
    super.semanticsTooltip,
    super.semanticsButton,
    super.semanticsChecked,
    super.semanticsExpanded,
    super.semanticsInMutuallyExclusiveGroup,
    super.autofocus,
    super.focusNode,
    super.onFocusChange,
    super.onHoverChange,
    super.onVariantChange,
    super.onPress,
    super.onLongPress,
    super.onDoubleTap,
    super.onSecondaryPress,
    super.onSecondaryLongPress,
    super.shortcuts,
    super.actions,
    super.prefix,
    super.subtitle,
    super.details,
    super.suffix,
    super.key,
  });
}

class ForuiTabs extends f.FTabs {
  ForuiTabs({
    required super.children,
    super.control,
    super.scrollable,
    super.physics,
    super.contentPhysics,
    super.style,
    super.onPress,
    super.mouseCursor,
    super.expands,
    super.key,
  });
}

typedef ForuiTabEntry = f.FTabEntry;
typedef ForuiItemGroup = f.FItemGroup;
typedef ForuiTextFormField = f.FTextFormField;
typedef ForuiTextField = f.FTextField;
typedef ForuiTextFieldControl = f.FTextFieldControl;
typedef ForuiSelect<T> = f.FSelect<T>;
typedef ForuiSelectControl<T> = f.FSelectControl<T>;
typedef ForuiResizable = f.FResizable;
typedef ForuiResizableRegion = f.FResizableRegion;
typedef ForuiDialog = f.FDialog;
typedef ForuiScaffold = f.FScaffold;
typedef ForuiCircularProgress = f.FCircularProgress;
typedef ForuiAccordion = f.FAccordion;
typedef ForuiAccordionItem = f.FAccordionItem;
typedef ForuiAccordionControl = f.FAccordionControl;
