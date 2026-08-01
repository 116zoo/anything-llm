import 'package:flutter/material.dart';

import '../../models/chat_message.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.messages,
    required this.onSend,
    required this.onCancel,
    required this.isStreaming,
  });

  final List<ChatMessage> messages;
  final Future<void> Function(String message) onSend;
  final VoidCallback onCancel;
  final bool isStreaming;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: widget.messages.map((message) {
                return ListTile(
                  title: Text(message.content),
                  subtitle: Text(message.role.name),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _controller)),
                IconButton(
                  onPressed: widget.isStreaming
                      ? widget.onCancel
                      : () async {
                          final text = _controller.text;
                          _controller.clear();
                          await widget.onSend(text);
                        },
                  icon: Icon(widget.isStreaming ? Icons.stop : Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
