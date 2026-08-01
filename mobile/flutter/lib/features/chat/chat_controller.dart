import 'dart:async';

import '../../models/chat_message.dart';

abstract class ChatApi {
  Stream<String> streamChat({
    required String workspaceSlug,
    required String? threadSlug,
    required String message,
  });
}

class ChatController {
  ChatController({
    required ChatApi api,
    required this.workspaceSlug,
    required this.threadSlug,
  }) : _api = api;

  final ChatApi _api;
  final String workspaceSlug;
  final String? threadSlug;
  final List<ChatMessage> messages = [];
  StreamSubscription<String>? _activeStream;
  bool isStreaming = false;

  Future<void> sendMessage(String message) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty || isStreaming) return;

    messages.add(ChatMessage.user(trimmed));
    isStreaming = true;
    final assistant = StringBuffer();
    final completer = Completer<void>();

    _activeStream = _api
        .streamChat(
          workspaceSlug: workspaceSlug,
          threadSlug: threadSlug,
          message: trimmed,
        )
        .listen(
      assistant.write,
      onError: (Object error, StackTrace stackTrace) {
        isStreaming = false;
        _activeStream = null;
        completer.completeError(error, stackTrace);
      },
      onDone: () {
        messages.add(ChatMessage.assistant(assistant.toString()));
        isStreaming = false;
        _activeStream = null;
        completer.complete();
      },
      cancelOnError: true,
    );

    return completer.future;
  }

  void cancelActiveStream() {
    _activeStream?.cancel();
    _activeStream = null;
    isStreaming = false;
  }
}
