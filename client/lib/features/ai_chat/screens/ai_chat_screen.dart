import 'package:material_ui/material_ui.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/features/ai_chat/providers/ai_chat_provider.dart';
import 'package:client/features/ai_chat/widgets/chat_input.dart';
import 'package:client/features/ai_chat/widgets/message_bubble.dart';
import 'package:client/features/ai_chat/widgets/suggested_prompt_chip.dart';
import 'package:client/features/ai_chat/widgets/ai_typing_indicator.dart';
import 'package:client/features/ai_chat/widgets/ai_agent_logo.dart';
import 'package:provider/provider.dart';

/// AI assistant chat screen.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _scrollController = ScrollController();
  int _lastMessageCount = 0;
  bool _wasLoading = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AiChatProvider>();
    final stateChanged =
        provider.messages.length != _lastMessageCount ||
        provider.isLoading != _wasLoading;
    _lastMessageCount = provider.messages.length;
    _wasLoading = provider.isLoading;
    if (stateChanged) {
      WidgetsBinding.instance.addPostFrameCallback(_scrollToEnd);
    }
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          scrolledUnderElevation: 0,
          backgroundColor: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 16,
          title: Row(
            children: [
              const AiAgentLogo(size: 38, iconSize: 20, circular: false),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Agent',
                      style: AppTextStyles.bodyLarge(context)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      provider.isLoading ? 'Thinking…' : 'Task assistant',
                      style: AppTextStyles.labelSmall(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            if (provider.messages.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.add_comment_outlined),
                tooltip: 'New chat',
                onPressed: () => provider.clearConversation(),
              ),
            if (provider.messages.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.more_horiz),
                onPressed: _showClearConfirmation,
                tooltip: 'Conversation options',
              ),
            const SizedBox(width: 4),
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
            if (provider.isLoading) const AiTypingIndicator(),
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
        final verticalPadding = compact ? 8.0 : 20.0;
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
                AiAgentLogo(
                  size: compact ? 52 : 64,
                  iconSize: compact ? 26 : 32,
                  circular: false,
                ),
                SizedBox(height: compact ? 10 : 18),
                Text(
                  'What can I help with?',
                  style: AppTextStyles.headlineMedium(
                    context,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: compact ? 6 : 8),
                Text(
                  'Manage tasks, plan your day, or find overdue work.',
                  style: AppTextStyles.bodyMedium(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: compact ? 12 : 24),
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
