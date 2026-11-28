import 'package:client/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Adds the branded gradient and soft accent shapes used across auth screens.
class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.surface,
                colorScheme.surfaceContainerHighest.withValues(alpha: 0.72),
              ],
            ),
          ),
        ),
        Positioned(
          top: -130,
          right: -100,
          child: _GlowCircle(
            size: 290,
            color: AppColors.primary.withValues(alpha: 0.08),
          ),
        ),
        Positioned(
          bottom: -130,
          left: -100,
          child: _GlowCircle(
            size: 280,
            color: AppColors.secondary.withValues(alpha: 0.09),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
