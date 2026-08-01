import 'package:flutter/material.dart';

import '../features/chat/chat_controller.dart';
import '../features/chat/chat_screen.dart';
import '../features/pairing/approval_wait_screen.dart';
import '../features/pairing/pairing_controller.dart';
import '../features/pairing/pairing_screen.dart';
import '../features/workspaces/workspace_controller.dart';
import '../features/workspaces/workspace_list_screen.dart';
import '../models/workspace_summary.dart';
import '../services/anythingllm_mobile_api.dart';
import '../services/connection_store.dart';
import '../services/secure_device_store.dart';
import 'routing.dart';

class AnythingLlmMobileApp extends StatefulWidget {
  const AnythingLlmMobileApp({super.key});

  @override
  State<AnythingLlmMobileApp> createState() => _AnythingLlmMobileAppState();
}

class _AnythingLlmMobileAppState extends State<AnythingLlmMobileApp> {
  late final AnythingLlmMobileApi _api;
  late final SecureDeviceStore _deviceStore;
  late final ConnectionStore _connectionStore;
  late final PairingController _pairingController;
  late final WorkspaceController _workspaceController;
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  List<WorkspaceSummary> _workspaces = const [];
  ChatController? _chatController;
  String? _workspaceError;

  @override
  void initState() {
    super.initState();
    _api = AnythingLlmMobileApi();
    _deviceStore = SecureDeviceStore();
    _connectionStore = ConnectionStore();
    _pairingController = PairingController(
      api: _api,
      deviceStore: _deviceStore,
      connectionStore: _connectionStore,
    );
    _workspaceController = WorkspaceController(api: _api);
  }

  Future<void> _register(String url, String deviceName) async {
    await _pairingController.registerFromUrl(url, deviceName);
    if (!mounted) return;
    if (_pairingController.state == PairingState.waitingApproval) {
      _navigatorKey.currentState?.pushReplacementNamed(AppRoutes.approval);
      return;
    }
    final message = _pairingController.errorMessage ?? 'Pairing failed';
    _messengerKey.currentState?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _checkApproval() async {
    try {
      final approved = await _pairingController.checkApproval();
      if (!mounted) return;
      if (!approved) return;
      await _loadWorkspaces();
      if (!mounted) return;
      _navigatorKey.currentState?.pushReplacementNamed(AppRoutes.workspaces);
    } catch (error) {
      if (!mounted) return;
      _messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _disconnect() async {
    await _deviceStore.clearToken();
    await _connectionStore.clear();
    _workspaces = const [];
    _chatController = null;
    if (!mounted) return;
    _navigatorKey.currentState?.pushReplacementNamed(AppRoutes.pairing);
  }

  Future<void> _loadWorkspaces() async {
    try {
      final workspaces = await _workspaceController.loadWorkspaces();
      if (!mounted) return;
      setState(() {
        _workspaces = workspaces;
        _workspaceError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _workspaceError = error.toString());
    }
  }

  Future<void> _openWorkspace(WorkspaceSummary workspace) async {
    await _connectionStore.saveLastWorkspace(workspace.slug);
    try {
      final content = await _workspaceController.loadWorkspaceContent(workspace.slug);
      _chatController = ChatController(
        api: _api,
        workspaceSlug: workspace.slug,
        threadSlug: content.threads.isEmpty ? null : content.threads.first.slug,
      );
      _chatController!.messages.addAll(content.chats);
      if (!mounted) return;
      _navigatorKey.currentState?.pushNamed(AppRoutes.chat);
    } catch (error) {
      if (!mounted) return;
      _messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _sendChatMessage(String message) async {
    final controller = _chatController;
    if (controller == null) return;
    await controller.sendMessage(message);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      title: 'AnythingLLM Mobile',
      theme: ThemeData(useMaterial3: true),
      initialRoute: AppRoutes.pairing,
      routes: {
        AppRoutes.pairing: (_) => PairingScreen(onSubmit: _register),
        AppRoutes.approval: (_) => ApprovalWaitScreen(
              serverHost: _pairingController.connection?.baseUrl ?? 'AnythingLLM',
              onRetry: _checkApproval,
              onDisconnect: _disconnect,
            ),
        AppRoutes.workspaces: (_) => WorkspaceListScreen(
              workspaces: _workspaces,
              error: _workspaceError,
              onRefresh: _loadWorkspaces,
              onOpenWorkspace: _openWorkspace,
            ),
        AppRoutes.chat: (_) {
          final controller = _chatController;
          return ChatScreen(
            messages: controller?.messages ?? const [],
            onSend: _sendChatMessage,
            onCancel: () {
              controller?.cancelActiveStream();
              setState(() {});
            },
            isStreaming: controller?.isStreaming ?? false,
          );
        },
      },
    );
  }
}
