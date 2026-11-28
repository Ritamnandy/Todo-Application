import 'package:material_ui/material_ui.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/features/ai_chat/providers/ai_chat_provider.dart';
import 'package:client/features/ai_chat/widgets/chat_input.dart';
import 'package:client/features/ai_chat/widgets/message_bubble.dart';
import 'package:client/features/ai_chat/widgets/suggested_prompt_chip.dart';
import 'package:provider/provider.dart';

/// AI assistant chat screen.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _scrollController = ScrollController();
  bool _shouldScroll = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AiChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _shouldScroll = true;
  }

  @override
  Widget build(BuildContext context) {
    if (_shouldScroll) {
      _shouldScroll = false;
      WidgetsBinding.instance.addPostFrameCallback(_scrollToEnd);
    }

    final provider = context.watch<AiChatProvider>();
    // final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AI Assistant'),
          actions: [
            if (provider.messages.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.add_comment_outlined),
                tooltip: 'New chat',
                onPressed: () => provider.clearConversation(),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _showClearConfirmation,
              tooltip: 'Clear conversation',
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: provider.messages.isEmpty
                  ? _buildEmptyState(context, provider)
                  : NotificationListener<ScrollNotification>(
                      onNotification: (_) => true,
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                        itemCount: provider.messages.length,
                        itemBuilder: (_, index) =>
                            MessageBubble(message: provider.messages[index]),
                      ),
                    ),
            ),
            if (provider.isLoading) _buildTypingIndicator(context),
            // const SizedBox(height: 200),
            ChatInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AiChatProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
        final compact = keyboardVisible || constraints.maxHeight < 440;
        final verticalPadding = compact ? 12.0 : 24.0;
        final minContentHeight = (constraints.maxHeight - verticalPadding * 2)
            .clamp(0.0, double.infinity);

        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(
            horizontal: 20,
            vertical: verticalPadding,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minContentHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: compact ? 48 : 72,
                  color: colorScheme.primary,
                ),
                SizedBox(height: compact ? 12 : 20),
                Text(
                  'Ask your AI assistant',
                  style: AppTextStyles.headlineMedium(
                    context,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: compact ? 8 : 12),
                Text(
                  'Try: "Show my pending tasks" or "Plan my day"',
                  style: AppTextStyles.bodyMedium(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: compact ? 16 : 32),
                if (keyboardVisible)
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: provider.suggestedPrompts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, index) => SuggestedPromptChip(
                        prompt: provider.suggestedPrompts[index],
                      ),
                    ),
                  )
                else
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: provider.suggestedPrompts
                        .map<Widget>(
                          (prompt) => SuggestedPromptChip(prompt: prompt),
                        )
                        .toList(growable: false),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 10,
            height: 10,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(colorScheme.primary),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'AI is typing',
            style: AppTextStyles.labelSmall(context).copyWith(
              color: colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  void _showClearConfirmation() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear conversation'),
        content: const Text('This will delete all messages in this chat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AiChatProvider>().clearConversation();
              Navigator.pop(dialogContext);
              setState(() {});
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _scrollToEnd(_) {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
}
