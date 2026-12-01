import 'package:forui/forui.dart';

/// Application-owned names for the current Forui theme API.
///
/// Forui 0.27.x exposes FTheme.neutral rather than the removed FThemes API.
/// Keep the app-level theme entry points centralized without depending on
/// removed upstream symbols.
abstract final class FThemes {
  static FThemeData get light => FTheme.neutral.light.desktop;
  static FThemeData get dark => FTheme.neutral.dark.desktop;
}
