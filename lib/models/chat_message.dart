enum ChatRole { user, assistant, system }

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    this.isStreamingPlaceholder = false,
  });

  final ChatRole role;
  final String content;
  final bool isStreamingPlaceholder;

  bool get isUser => role == ChatRole.user;
  bool get isAssistant => role == ChatRole.assistant;
}
