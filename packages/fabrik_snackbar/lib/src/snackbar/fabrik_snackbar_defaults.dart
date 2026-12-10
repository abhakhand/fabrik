// Kept until the material_ui migration; see AGENTS.md.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Default values used by [FabrikSnackbar] when no overrides are provided.
///
/// These values help ensure consistent styling and behavior across all
/// snackbar variants (success, error, info, etc.).
class FabrikSnackbarDefaults {
  // ─────────────────────────────────────────────────────
  // General
  // ─────────────────────────────────────────────────────

  /// Default duration before the snackbar auto-dismisses.
  static const Duration defaultDuration = Duration(seconds: 3);

  /// Default background color of a [FabrikSnackbarConfig].
  static const Color defaultBackgroundColor = Color(0xFF323232);

  // ─────────────────────────────────────────────────────
  // Icon
  // ─────────────────────────────────────────────────────

  /// Default size of the leading icon in the snackbar.
  static const double defaultIconSize = 32.0;

  /// Default color of the leading icon.
  static const Color defaultIconColor = Colors.white;

  // ─────────────────────────────────────────────────────
  // Snackbar Container
  // ─────────────────────────────────────────────────────

  /// Default maximum width of the snackbar (used on wider screens).
  static const double defaultMaxWidth = 480.0;

  /// Default margin around the snackbar container.
  static const EdgeInsets defaultMargin = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  );

  /// Default internal padding within the snackbar.
  static const EdgeInsets defaultPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );

  /// Default border radius for rounded snackbar corners.
  static const BorderRadius defaultBorderRadius = BorderRadius.all(
    Radius.circular(8),
  );

  // ─────────────────────────────────────────────────────
  // Background Interaction
  // ─────────────────────────────────────────────────────

  /// Default blur value for background if blur is enabled.
  static const double defaultBarrierBlur = 0.0;

  /// Default tint of the full-screen barrier when interaction is blocked and
  /// no [FabrikSnackbarConfig.barrierColor] is given.
  static const Color defaultBarrierColor = Color(0x50000000);

  // ─────────────────────────────────────────────────────
  // Text
  // ─────────────────────────────────────────────────────

  /// Default font size for the snackbar title.
  static const double defaultTitleFontSize = 16.0;

  /// Default font size for the snackbar message.
  static const double defaultMessageFontSize = 14.0;

  /// Default font weight for the snackbar title.
  static const FontWeight defaultTitleFontWeight = FontWeight.bold;

  /// Default text color used for title and message.
  static const Color defaultTextColor = Colors.white;

  /// Default text style applied to a plain-[String] title.
  ///
  /// Used when [FabrikSnackbarConfig.titleStyle] is not provided.
  static const TextStyle defaultTitleStyle = TextStyle(
    fontWeight: defaultTitleFontWeight,
    color: defaultTextColor,
    fontSize: defaultTitleFontSize,
  );

  /// Default text style applied to a plain-[String] message.
  ///
  /// Used when [FabrikSnackbarConfig.messageStyle] is not provided.
  static const TextStyle defaultMessageStyle = TextStyle(
    color: defaultTextColor,
    fontSize: defaultMessageFontSize,
  );
}
