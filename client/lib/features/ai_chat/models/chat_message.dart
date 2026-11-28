/// Sender of a chat message.
enum MessageSender { user, ai }

/// A single message in the AI conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.isError = false,
  });

  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isError;

  bool get isUser => sender == MessageSender.user;

  factory ChatMessage.user(String text) => ChatMessage(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    text: text,
    sender: MessageSender.user,
    timestamp: DateTime.now(),
  );

  factory ChatMessage.ai(String text) => ChatMessage(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    text: text,
    sender: MessageSender.ai,
    timestamp: DateTime.now(),
  );

  factory ChatMessage.error(String text) => ChatMessage(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    text: text,
    sender: MessageSender.ai,
    timestamp: DateTime.now(),
    isError: true,
  );

  ChatMessage copyWith({String? text, MessageSender? sender, bool? isError}) {
    return ChatMessage(
      id: id,
      text: text ?? this.text,
      sender: sender ?? this.sender,
      timestamp: timestamp,
      isError: isError ?? this.isError,
    );
  }
}
