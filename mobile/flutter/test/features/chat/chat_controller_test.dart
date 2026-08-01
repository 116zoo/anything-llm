import 'package:flutter_test/flutter_test.dart';
import 'package:anythingllm_mobile/features/chat/chat_controller.dart';

class FakeChatApi implements ChatApi {
  @override
  Stream<String> streamChat({
    required String workspaceSlug,
    required String? threadSlug,
    required String message,
  }) async* {
    yield 'Hello';
    yield ' world';
  }
}

void main() {
  test('sendMessage appends user and assistant messages', () async {
    final controller = ChatController(
      api: FakeChatApi(),
      workspaceSlug: 'research',
      threadSlug: null,
    );
    await controller.sendMessage('Hi');

    expect(controller.messages.first.content, 'Hi');
    expect(controller.messages.last.content, 'Hello world');
  });
}
