import '../../models/chat_message.dart';
import '../../models/workspace_summary.dart';
import '../../models/workspace_thread.dart';

abstract class WorkspaceApi {
  Future<Map<String, dynamic>> sendCommand(
    String command,
    Map<String, dynamic> body,
  );
}

class WorkspaceContent {
  const WorkspaceContent({required this.threads, required this.chats});

  final List<WorkspaceThread> threads;
  final List<ChatMessage> chats;
}

class WorkspaceController {
  WorkspaceController({required WorkspaceApi api}) : _api = api;

  final WorkspaceApi _api;

  Future<List<WorkspaceSummary>> loadWorkspaces() async {
    final response = await _api.sendCommand('workspaces', {});
    final rows = response['workspaces'] as List<dynamic>? ?? [];
    return rows
        .map((row) => WorkspaceSummary.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<WorkspaceContent> loadWorkspaceContent(String workspaceSlug) async {
    final response = await _api.sendCommand(
      'workspace-content',
      {'workspaceSlug': workspaceSlug},
    );
    final threadRows = response['threads'] as List<dynamic>? ?? [];
    final chatRows = response['chats'] as List<dynamic>? ?? [];
    return WorkspaceContent(
      threads: threadRows
          .map((row) => WorkspaceThread.fromJson(row as Map<String, dynamic>))
          .toList(),
      chats: chatRows
          .map((row) => ChatMessage.fromWorkspaceChat(row as Map<String, dynamic>))
          .toList(),
    );
  }
}
