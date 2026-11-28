import 'package:material_ui/material_ui.dart';

/// Accessible Google sign-in button with a native-feeling press/loading state.
class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.label = 'Continue with Google',
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final String label;
  final bool isLoading;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? colorScheme.surfaceContainerHighest
        : Colors.white;

    return Semantics(
      button: true,
      enabled: !widget.isLoading,
      label: widget.label,
      value: widget.isLoading ? 'Opening secure sign-in' : null,
      liveRegion: widget.isLoading,
      child: ExcludeSemantics(
        child: AnimatedScale(
          scale: _isPressed && !widget.isLoading ? 0.985 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: Material(
              color: backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isDark
                      ? colorScheme.outlineVariant
                      : const Color(0xFFDADCE0),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.isLoading ? null : widget.onPressed,
                onHighlightChanged: (pressed) {
                  if (_isPressed != pressed) {
                    setState(() => _isPressed = pressed);
                  }
                },
                splashColor: colorScheme.primary.withValues(alpha: 0.08),
                highlightColor: colorScheme.primary.withValues(alpha: 0.04),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: widget.isLoading
                      ? Row(
                          key: const ValueKey('google-sign-in-loading'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Connecting to Google…',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        )
                      : Row(
                          key: const ValueKey('google-sign-in-idle'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'asset/google.png',
                              width: 22,
                              height: 22,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              widget.label,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: colorScheme.onSurface),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
