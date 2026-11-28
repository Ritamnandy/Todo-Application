import 'package:client/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:client/app/theme/app_text_styles.dart';

/// Reusable error state with a retry callback.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon = Icons.error_outline,
    this.retryLabel = 'Try again',
  });

  final String message;
  final VoidCallback onRetry;
  final IconData icon;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTextStyles.bodyLarge(
                context,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: retryLabel,
              variant: AppButtonVariant.outlined,
              onPressed: onRetry,
              fullWidth: true,
            ),
          ],
        ),
      ),
    );
  }
}
