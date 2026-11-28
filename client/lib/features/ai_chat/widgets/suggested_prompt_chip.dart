import 'package:material_ui/material_ui.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/features/ai_chat/providers/ai_chat_provider.dart';
import 'package:provider/provider.dart';

/// Chip that sends a suggested prompt when tapped.
class SuggestedPromptChip extends StatelessWidget {
  const SuggestedPromptChip({super.key, required this.prompt});

  final String prompt;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.read<AiChatProvider>().sendMessage(prompt),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.arrow_outward_rounded,
              size: 17,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                prompt,
                style: AppTextStyles.labelMedium(context)
                    .copyWith(color: colorScheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
