enum ChatRole { user, assistant, system }

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
  });

  final ChatRole role;
  final String content;

  factory ChatMessage.user(String content) {
    return ChatMessage(role: ChatRole.user, content: content);
  }

  factory ChatMessage.assistant(String content) {
    return ChatMessage(role: ChatRole.assistant, content: content);
  }

  factory ChatMessage.fromWorkspaceChat(Map<String, dynamic> json) {
    final prompt = json['prompt'] as String?;
    final response = json['response'] as String?;
    return ChatMessage.assistant(response ?? prompt ?? '');
  }
}
