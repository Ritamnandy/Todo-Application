import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:client/features/ai_chat/models/chat_message.dart';
import 'package:client/features/ai_chat/providers/ai_chat_provider.dart';
import 'package:client/features/ai_chat/widgets/chat_input.dart';
import 'package:client/features/ai_chat/widgets/ai_typing_indicator.dart';

import 'fakes/fake_ai_chat_service.dart';

void main() {
  group('AiChatProvider', () {
    late FakeAiChatService service;
    late AiChatProvider provider;

    setUp(() {
      service = FakeAiChatService();
      provider = AiChatProvider(aiChatService: service);
    });

    test('sendMessage appends user and AI messages', () async {
      service.onSend = (msg) => 'Reply to: $msg';

      await provider.sendMessage('Hello');

      expect(provider.messages.length, 2);
      expect(provider.messages.first.text, 'Hello');
      expect(provider.messages.first.sender, MessageSender.user);
      expect(provider.messages.last.text, 'Reply to: Hello');
      expect(provider.messages.last.sender, MessageSender.ai);
      expect(provider.lastUserMessage?.text, 'Hello');
      expect(provider.isLoading, isFalse);
    });

    test('sendMessage call is forwarded to the service', () async {
      await provider.sendMessage('Plan my day');

      expect(service.sendCallCount, 1);
      expect(service.lastMessage, 'Plan my day');
    });

    test(
      'conversation id is reused and refreshed when chat is cleared',
      () async {
        await provider.sendMessage('First message');
        final conversationId = service.lastConversationId;

        await provider.sendMessage('Follow-up message');
        expect(service.lastConversationId, conversationId);

        provider.clearConversation();
        await provider.sendMessage('New conversation');

        expect(service.lastConversationId, isNot(conversationId));
      },
    );

    test('sendMessage error adds error message and sets error', () async {
      service.throwOnSend = true;

      await provider.sendMessage('Broken');

      expect(provider.error, isNotNull);
      expect(provider.messages.last.isError, isTrue);
      expect(provider.isLoading, isFalse);
    });

    test('retry resends the last user message', () async {
      service.onSend = (msg) => 'Reply to: $msg';
      await provider.sendMessage('First');
      service.throwOnSend = true;
      await provider.sendMessage('Second');
      expect(provider.messages.where((m) => m.isError).length, 1);

      service.throwOnSend = false;
      await provider.retry();

      expect(service.lastMessage, 'Second');
      expect(provider.error, isNull);
    });

    test('clearConversation removes all messages', () async {
      service.onSend = (msg) => 'Reply';
      await provider.sendMessage('Hello');
      expect(provider.messages.isNotEmpty, isTrue);

      provider.clearConversation();

      expect(provider.messages.isEmpty, isTrue);
      expect(provider.error, isNull);
      expect(provider.lastUserMessage, isNull);
    });

    test('suggested prompts are available', () {
      expect(provider.suggestedPrompts, isNotEmpty);
      expect(provider.suggestedPrompts, contains('Show my pending tasks.'));
      expect(
        provider.suggestedPrompts,
        contains("Add 'Review budget' as a high priority task."),
      );
      expect(
        provider.suggestedPrompts,
        contains("Mark 'Review budget' as completed."),
      );
      expect(
        provider.suggestedPrompts,
        contains("Delete the task called 'Review budget'."),
      );
    });
  });

  testWidgets('chat composer rotates task hints every 3 seconds', (
    tester,
  ) async {
    final provider = AiChatProvider(aiChatService: FakeAiChatService());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: Scaffold(body: ChatInput())),
      ),
    );

    expect(find.text('Ask about your tasks'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('chat-hint-switcher')),
        matching: find.byType(FadeTransition),
      ),
      findsNWidgets(2),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('What should I focus on today?'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('AI typing indicator displays three animated dots', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AiTypingIndicator())),
    );

    for (var index = 0; index < 3; index++) {
      expect(find.byKey(ValueKey('ai-typing-dot-$index')), findsOneWidget);
    }

    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
