// app_colors.dart

import 'package:material_ui/material_ui.dart';

/// Modern semantic color tokens for light and dark themes.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------
  static const Color primary = Color(0xFFE85D55);
  static const Color primaryDark = Color(0xFFC74640);
  static const Color primaryLight = Color(0xFFFF8A80);
  static const Color secondary = Color(0xFFA9CF89);
  static const Color accent = Color(0xFFFF9C78);
  static const Color aiAgentGreen = Color(0xFF34785E);
  static const Color aiAgentGreenDark = Color(0xFF245B48);

  // ---------------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------------
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ---------------------------------------------------------------------------
  // Gradients
  // ---------------------------------------------------------------------------
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8275), Color(0xFFE85D55)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA9CF89), Color(0xFF66BFC0)],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8275), Color(0xFFE85D55)],
  );

  static const LinearGradient aiAgentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [aiAgentGreen, aiAgentGreenDark],
  );

  // ---------------------------------------------------------------------------
  // Light theme
  // ---------------------------------------------------------------------------
  static const Color lightBackground = Color(0xFFF7F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF0F1F8);
  static const Color lightOnSurface = Color(0xFF0F1020);
  static const Color lightOnSurfaceVariant = Color(0xFF6B6D80);
  static const Color lightOutline = Color(0xFFD9DBE8);
  static const Color lightOutlineVariant = Color(0xFFEBECF4);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFFCE5E2);
  static const Color lightSecondaryContainer = Color(0xFFEAF4E0);
  static const Color lightShadow = Color(0x14E85D55);
  static const Color lightGlass = Color(0xB3FFFFFF); // frosted card overlay

  // ---------------------------------------------------------------------------
  // Dark theme
  // ---------------------------------------------------------------------------
  static const Color darkBackground = Color(0xFF272C36);
  static const Color darkSurface = Color(0xFF303642);
  static const Color darkSurfaceVariant = Color(0xFF3A414D);
  static const Color darkSurfaceElevated = Color(0xFF414957);
  static const Color darkOnSurface = Color(0xFFF4F5F7);
  static const Color darkOnSurfaceVariant = Color(0xFFADB4C0);
  static const Color darkOutline = Color(0xFF4A5260);
  static const Color darkOutlineVariant = Color(0xFF3B424E);
  static const Color darkPrimary = Color(0xFFFF7B70);
  static const Color darkOnPrimary = Color(0xFF321714);
  static const Color darkSecondary = Color(0xFFB7D995);
  static const Color darkOnSecondary = Color(0xFF1C2A16);
  static const Color darkPrimaryContainer = Color(0xFF58333A);
  static const Color darkSecondaryContainer = Color(0xFF34452F);
  static const Color darkShadow = Color(0x66000000);
  static const Color darkGlass = Color(0x99191A2A); // frosted card overlay

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  static ColorScheme get lightScheme => const ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: lightOnPrimary,
    primaryContainer: lightPrimaryContainer,
    secondary: secondary,
    onSecondary: lightOnSecondary,
    secondaryContainer: lightSecondaryContainer,
    error: error,
    onError: Colors.white,
    surface: lightSurface,
    onSurface: lightOnSurface,
    surfaceContainerHighest: lightSurfaceVariant,
    onSurfaceVariant: lightOnSurfaceVariant,
    outline: lightOutline,
    outlineVariant: lightOutlineVariant,
    shadow: lightShadow,
  );

  static ColorScheme get darkScheme => const ColorScheme(
    brightness: Brightness.dark,
    primary: darkPrimary,
    onPrimary: darkOnPrimary,
    primaryContainer: darkPrimaryContainer,
    secondary: darkSecondary,
    onSecondary: darkOnSecondary,
    secondaryContainer: darkSecondaryContainer,
    error: error,
    onError: Colors.white,
    surface: darkSurface,
    onSurface: darkOnSurface,
    surfaceContainerHighest: darkSurfaceVariant,
    onSurfaceVariant: darkOnSurfaceVariant,
    outline: darkOutline,
    outlineVariant: darkOutlineVariant,
    shadow: darkShadow,
  );
}
