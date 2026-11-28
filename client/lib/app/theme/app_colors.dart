// app_colors.dart

import 'package:material_ui/material_ui.dart';

/// Modern semantic color tokens for light and dark themes.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------
  static const Color primary = Color(0xFF6D4AFF); // vivid violet
  static const Color primaryDark = Color(0xFF5430E0);
  static const Color primaryLight = Color(0xFF9B83FF);
  static const Color secondary = Color(0xFF06B6D4); // fresh cyan
  static const Color accent = Color(0xFFFF6B9D); // soft pink highlight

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
    colors: [Color(0xFF6D4AFF), Color(0xFF3B82F6)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF06B6D4), Color(0xFF6D4AFF)],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B9D), Color(0xFFFFA06B)],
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
  static const Color lightPrimaryContainer = Color(0xFFEDE9FF);
  static const Color lightSecondaryContainer = Color(0xFFD9F6FC);
  static const Color lightShadow = Color(0x146D4AFF); // soft tinted shadow
  static const Color lightGlass = Color(0xB3FFFFFF); // frosted card overlay

  // ---------------------------------------------------------------------------
  // Dark theme
  // ---------------------------------------------------------------------------
  static const Color darkBackground = Color(0xFF0B0B14);
  static const Color darkSurface = Color(0xFF14141F);
  static const Color darkSurfaceVariant = Color(0xFF1D1D2B);
  static const Color darkSurfaceElevated = Color(0xFF252536); // dialogs, sheets
  static const Color darkOnSurface = Color(0xFFF4F4FB);
  static const Color darkOnSurfaceVariant = Color(0xFF9D9FB5);
  static const Color darkOutline = Color(0xFF3A3B50);
  static const Color darkOutlineVariant = Color(0xFF26273A);
  static const Color darkPrimary = Color(0xFF9B83FF);
  static const Color darkOnPrimary = Color(0xFF1A0B5C);
  static const Color darkSecondary = Color(0xFF3DD6EE);
  static const Color darkOnSecondary = Color(0xFF00363F);
  static const Color darkPrimaryContainer = Color(0xFF2E2468);
  static const Color darkSecondaryContainer = Color(0xFF0E3A45);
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
