import 'package:material_ui/material_ui.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/features/ai_chat/models/chat_message.dart';

/// A single chat message bubble with sender-specific styling.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isUser = message.sender == MessageSender.user;
    final isError = message.isError;

    Color bubbleColor;
    Color textColor;
    if (isError) {
      bubbleColor = colorScheme.error.withOpacity(0.1);
      textColor = colorScheme.error;
    } else if (isUser) {
      bubbleColor = colorScheme.primary;
      textColor = colorScheme.onPrimary;
    } else {
      bubbleColor = colorScheme.surfaceContainerHighest;
      textColor = colorScheme.onSurface;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
              bottomRight: isUser ? Radius.zero : const Radius.circular(16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: AppTextStyles.bodyMedium(context)
                    .copyWith(color: textColor, height: 1.4),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                    style: AppTextStyles.labelSmall(context).copyWith(
                      color: isUser
                          ? colorScheme.onPrimary.withOpacity(0.7)
                          : colorScheme.onSurfaceVariant.withOpacity(0.7),
                    ),
                  ),
                  if (isError) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.error_outline,
                      size: 14,
                      color: colorScheme.error,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
