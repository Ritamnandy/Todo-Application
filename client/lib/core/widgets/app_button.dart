import 'package:client/app/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Button variant used by [AppButton].
enum AppButtonVariant { elevated, outlined, text }

/// Reusable, theme-aware action button with built-in loading state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.elevated,
    this.fullWidth = false,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final bool fullWidth;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveOnPressed = isLoading ? null : onPressed;

    Widget child;
    if (isLoading) {
      child = const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else {
      child = Text(text, style: AppTextStyles.buttonMedium(context));
    }

    Widget button;
    switch (variant) {
      case AppButtonVariant.elevated:
        button = ElevatedButton(
          onPressed: effectiveOnPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? colorScheme.primary,
            foregroundColor: foregroundColor ?? colorScheme.onPrimary,
            padding: padding ?? const EdgeInsets.symmetric(vertical: 16),
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            minimumSize: fullWidth ? null : Size.zero,
          ),
          child: child,
        );
      case AppButtonVariant.outlined:
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: foregroundColor ?? colorScheme.onSurface,
            side: BorderSide(color: colorScheme.outlineVariant),
            padding: padding ?? const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            minimumSize: fullWidth ? null : Size.zero,
          ),
          child: child,
        );
      case AppButtonVariant.text:
        button = TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            foregroundColor: foregroundColor ?? colorScheme.primary,
            padding: padding ?? const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            minimumSize: fullWidth ? null : Size.zero,
          ),
          child: child,
        );
    }

    // Keep the button wide without requesting an infinite height. Auth forms
    // place buttons in a SingleChildScrollView, where vertical space is
    // unbounded and SizedBox.expand cannot be laid out.
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
