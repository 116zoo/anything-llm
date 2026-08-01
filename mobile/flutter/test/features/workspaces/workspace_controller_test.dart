import 'package:flutter_test/flutter_test.dart';
import 'package:anythingllm_mobile/features/workspaces/workspace_controller.dart';

class FakeWorkspaceApi implements WorkspaceApi {
  @override
  Future<Map<String, dynamic>> sendCommand(
    String command,
    Map<String, dynamic> body,
  ) async {
    if (command == 'workspaces') {
      return {
        'workspaces': [
          {
            'name': 'Research',
            'slug': 'research',
            'threadCount': 1,
            'chatCount': 3,
            'platform': 'server',
          }
        ]
      };
    }
    if (command == 'workspace-content') {
      return {
        'threads': [
          {'id': 0, 'name': 'Default Thread', 'slug': 'default-thread'}
        ],
        'chats': [],
      };
    }
    return {};
  }
}

void main() {
  test('loadWorkspaces parses server workspaces', () async {
    final controller = WorkspaceController(api: FakeWorkspaceApi());
    final workspaces = await controller.loadWorkspaces();
    expect(workspaces.single.slug, 'research');
  });

  test('loadWorkspaceContent parses default thread', () async {
    final controller = WorkspaceController(api: FakeWorkspaceApi());
    final content = await controller.loadWorkspaceContent('research');
    expect(content.threads.single.slug, 'default-thread');
    expect(content.chats, isEmpty);
  });
}
