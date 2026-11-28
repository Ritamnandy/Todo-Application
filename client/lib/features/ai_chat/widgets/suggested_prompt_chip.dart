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
    return ActionChip(
      label: Text(prompt, style: AppTextStyles.labelMedium(context)),
      onPressed: () => context.read<AiChatProvider>().sendMessage(prompt),
    );
  }
}
