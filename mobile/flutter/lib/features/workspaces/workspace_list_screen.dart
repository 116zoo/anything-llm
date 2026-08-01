import 'package:flutter/material.dart';

import '../../models/workspace_summary.dart';

class WorkspaceListScreen extends StatelessWidget {
  const WorkspaceListScreen({
    super.key,
    required this.workspaces,
    required this.onOpenWorkspace,
    this.onRefresh,
    this.error,
  });

  final List<WorkspaceSummary> workspaces;
  final void Function(WorkspaceSummary workspace) onOpenWorkspace;
  final Future<void> Function()? onRefresh;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workspaces'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: error != null
          ? Center(child: Text(error!))
          : RefreshIndicator(
              onRefresh: onRefresh ?? () async {},
              child: ListView.builder(
                itemCount: workspaces.length,
                itemBuilder: (context, index) {
                  final workspace = workspaces[index];
                  return ListTile(
                    title: Text(workspace.name),
                    subtitle: Text(
                      '${workspace.threadCount} threads - ${workspace.chatCount} chats',
                    ),
                    trailing: Text(workspace.platform),
                    onTap: () => onOpenWorkspace(workspace),
                  );
                },
              ),
            ),
    );
  }
}
