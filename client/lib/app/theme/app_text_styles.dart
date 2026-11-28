// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';

/// Centralized typography tokens.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base(
    BuildContext context, {
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double? letterSpacing,
    double height = 1.4,
  }) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing,
          height: height,
        ) ??
        TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing,
          height: height,
        );
  }

  // Headlines
  static TextStyle displayLarge(BuildContext context, {Color? color}) => _base(
    context,
    fontSize: 32,
    fontWeight: FontWeight.w300,
    color: color,
    letterSpacing: -0.5,
    height: 1.1,
  );

  static TextStyle headlineLarge(BuildContext context, {Color? color}) => _base(
    context,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: color,
    height: 1.2,
  );

  static TextStyle headlineMedium(
    BuildContext context, {
    Color? color,
    required FontWeight fontWeight,
  }) => _base(
    context,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: color,
    height: 1.2,
  );

  static TextStyle headlineSmall(BuildContext context, {Color? color}) => _base(
    context,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.2,
  );

  // Body
  static TextStyle bodyLarge(BuildContext context, {Color? color}) =>
      _base(context, fontSize: 16, fontWeight: FontWeight.normal, color: color);

  static TextStyle bodyMedium(BuildContext context, {Color? color}) =>
      _base(context, fontSize: 14, fontWeight: FontWeight.normal, color: color);

  static TextStyle bodySmall(BuildContext context, {Color? color}) =>
      _base(context, fontSize: 12, fontWeight: FontWeight.normal, color: color);

  // Labels
  static TextStyle labelLarge(BuildContext context, {Color? color}) => _base(
    context,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.2,
  );

  static TextStyle labelMedium(BuildContext context, {Color? color}) => _base(
    context,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: color,
    height: 1.2,
  );

  static TextStyle labelSmall(BuildContext context, {Color? color}) => _base(
    context,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: color,
    height: 1.2,
  );

  // Buttons
  static TextStyle buttonMedium(BuildContext context, {Color? color}) => _base(
    context,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.2,
  );
}
