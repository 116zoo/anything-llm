import 'package:shared_preferences/shared_preferences.dart';

import '../features/pairing/pairing_controller.dart';

class ConnectionStore implements MobileConnectionStore {
  static const _baseUrlKey = 'anythingllm_base_url';
  static const _deviceNameKey = 'anythingllm_device_name';
  static const _workspaceSlugKey = 'anythingllm_workspace_slug';
  static const _threadSlugKey = 'anythingllm_thread_slug';

  @override
  Future<void> saveBaseUrl(String baseUrl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, baseUrl);
  }

  Future<String?> readBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_baseUrlKey);
  }

  @override
  Future<void> saveDeviceName(String deviceName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deviceNameKey, deviceName);
  }

  Future<String?> readDeviceName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_deviceNameKey);
  }

  Future<void> saveLastWorkspace(String workspaceSlug) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_workspaceSlugKey, workspaceSlug);
  }

  Future<String?> readLastWorkspace() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_workspaceSlugKey);
  }

  Future<void> saveLastThread(String threadSlug) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_threadSlugKey, threadSlug);
  }

  Future<String?> readLastThread() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_threadSlugKey);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_baseUrlKey);
    await prefs.remove(_deviceNameKey);
    await prefs.remove(_workspaceSlugKey);
    await prefs.remove(_threadSlugKey);
  }
}
