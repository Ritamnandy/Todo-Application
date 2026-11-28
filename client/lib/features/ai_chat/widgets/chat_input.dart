import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:client/features/ai_chat/providers/ai_chat_provider.dart';
import 'package:provider/provider.dart';

const _chatInputHints = [
  'Ask about your tasks',
  'What should I focus on today?',
  'Show me tasks due today',
  'Which tasks are overdue?',
  'Add a new task to my list',
  'Mark a task as completed',
  "Update a task's due date",
  'Find my highest-priority task',
  'Help me plan my day',
  'Delete a task I no longer need',
];

/// Codex-style multiline composer for the AI assistant.
class ChatInput extends StatefulWidget {
  const ChatInput({super.key});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;
  bool _isFocused = false;
  int _hintIndex = 0;
  late final Timer _hintTimer;

  @override
  void initState() {
    super.initState();
    _hintTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      if (_hasText || context.read<AiChatProvider>().isLoading) return;
      setState(() {
        _hintIndex = (_hintIndex + 1) % _chatInputHints.length;
      });
    });
  }

  @override
  void dispose() {
    _hintTimer.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send([String? message]) {
    final text = (message ?? _controller.text).trim();
    if (text.isEmpty || context.read<AiChatProvider>().isLoading) return;
    context.read<AiChatProvider>().sendMessage(text);
    _controller.clear();
    setState(() => _hasText = false);
  }

  void _showPromptPicker() {
    final prompts = context.read<AiChatProvider>().suggestedPrompts;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
              child: Text(
                'Try a prompt',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final prompt in prompts)
              ListTile(
                leading: const FaIcon(FontAwesomeIcons.wandMagicSparkles),
                title: Text(prompt),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _send(prompt);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AiChatProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final canSend = _hasText && !provider.isLoading;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _isFocused
                ? colorScheme.primary.withValues(alpha: 0.75)
                : colorScheme.outlineVariant.withValues(alpha: 0.85),
            width: _isFocused ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 10),
              child: Row(
                children: [
                  FaIcon(
                    FontAwesomeIcons.wandMagicSparkles,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'AI Agent',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: colorScheme.onSurface),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.6,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    provider.isLoading ? 'Thinking' : 'Task assistant',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.65),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
              child: Focus(
                onFocusChange: (focused) {
                  if (_isFocused != focused) {
                    setState(() => _isFocused = focused);
                  }
                },
                child: Semantics(
                  hint: provider.isLoading
                      ? 'AI is thinking'
                      : _chatInputHints[_hintIndex],
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        enabled: !provider.isLoading,
                        minLines: 1,
                        maxLines: 5,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        onChanged: (text) {
                          final hasText = text.trim().isNotEmpty;
                          if (_hasText != hasText) {
                            setState(() => _hasText = hasText);
                          }
                        },
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: colorScheme.onSurface),
                        decoration: const InputDecoration(
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 9),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                        ),
                      ),
                      if (!_hasText)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: ClipRect(
                                child: AnimatedSwitcher(
                                  key: const ValueKey('chat-hint-switcher'),
                                  duration: const Duration(milliseconds: 420),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, animation) {
                                    final curvedAnimation = CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                      reverseCurve: Curves.easeInCubic,
                                    );
                                    final slide = Tween<Offset>(
                                      begin: const Offset(0, 0.45),
                                      end: Offset.zero,
                                    ).animate(curvedAnimation);
                                    final scale = Tween<double>(
                                      begin: 0.97,
                                      end: 1,
                                    ).animate(curvedAnimation);
                                    return FadeTransition(
                                      opacity: curvedAnimation,
                                      child: SlideTransition(
                                        position: slide,
                                        child: ScaleTransition(
                                          scale: scale,
                                          alignment: Alignment.centerLeft,
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    provider.isLoading
                                        ? 'AI is thinking…'
                                        : _chatInputHints[_hintIndex],
                                    key: ValueKey(
                                      provider.isLoading
                                          ? 'thinking'
                                          : _hintIndex,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Suggested prompts',
                    onPressed: provider.isLoading ? null : _showPromptPicker,
                    icon: const FaIcon(FontAwesomeIcons.plus),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.listCheck,
                          size: 15,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Tasks',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: canSend
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      tooltip: provider.isLoading ? 'Sending message' : 'Send',
                      onPressed: canSend ? _send : null,
                      constraints: const BoxConstraints.tightFor(
                        width: 38,
                        height: 38,
                      ),
                      padding: EdgeInsets.zero,
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        child: provider.isLoading
                            ? SizedBox.square(
                                key: const ValueKey('sending'),
                                dimension: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              )
                            : FaIcon(
                                FontAwesomeIcons.arrowUp,
                                key: const ValueKey('send'),
                                size: 20,
                                color: canSend
                                    ? colorScheme.onPrimary
                                    : colorScheme.onSurfaceVariant,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
