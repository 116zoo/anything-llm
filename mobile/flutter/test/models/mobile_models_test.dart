import 'package:flutter_test/flutter_test.dart';
import 'package:anythingllm_mobile/models/mobile_connection.dart';
import 'package:anythingllm_mobile/models/workspace_summary.dart';
import 'package:anythingllm_mobile/models/workspace_thread.dart';
import 'package:anythingllm_mobile/models/chat_message.dart';

void main() {
  test('MobileConnection parses registration response', () {
    final connection = MobileConnection.fromJson({
      'baseUrl': 'https://llm.example.com/api/mobile',
      'deviceToken': 'token-123',
      'platform': 'server',
    });

    expect(connection.baseUrl, 'https://llm.example.com/api/mobile');
    expect(connection.deviceToken, 'token-123');
    expect(connection.platform, 'server');
  });

  test('WorkspaceSummary parses mobile workspace response', () {
    final workspace = WorkspaceSummary.fromJson({
      'name': 'Research',
      'slug': 'research',
      'threadCount': 2,
      'chatCount': 10,
      'platform': 'server',
    });

    expect(workspace.name, 'Research');
    expect(workspace.slug, 'research');
    expect(workspace.threadCount, 2);
    expect(workspace.chatCount, 10);
    expect(workspace.platform, 'server');
  });

  test('WorkspaceThread supports the default thread', () {
    final thread = WorkspaceThread.fromJson({
      'id': 0,
      'name': 'Default Thread',
      'slug': 'default-thread',
    });

    expect(thread.id, 0);
    expect(thread.slug, 'default-thread');
  });

  test('ChatMessage creates user and assistant messages', () {
    expect(ChatMessage.user('Hi').role, ChatRole.user);
    expect(ChatMessage.assistant('Hello').role, ChatRole.assistant);
  });
}
