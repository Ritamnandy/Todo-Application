import 'package:flutter_test/flutter_test.dart';
import 'package:client/features/ai_chat/models/chat_message.dart';
import 'package:client/features/ai_chat/providers/ai_chat_provider.dart';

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
    });
  });
}
