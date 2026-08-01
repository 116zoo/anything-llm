import 'package:flutter/material.dart';

class ApprovalWaitScreen extends StatelessWidget {
  const ApprovalWaitScreen({
    super.key,
    required this.serverHost,
    required this.onRetry,
    required this.onDisconnect,
  });

  final String serverHost;
  final VoidCallback onRetry;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Waiting for approval')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Server: $serverHost'),
            const SizedBox(height: 12),
            const Text('Approve this device in AnythingLLM mobile settings.'),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton(onPressed: onRetry, child: const Text('Retry')),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: onDisconnect,
                  child: const Text('Disconnect'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
