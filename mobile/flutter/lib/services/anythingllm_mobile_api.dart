import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../features/chat/chat_controller.dart';
import '../features/chat/sse_client.dart';
import '../features/pairing/pairing_controller.dart';
import '../features/workspaces/workspace_controller.dart';
import '../models/mobile_connection.dart';

class MobileApiException implements Exception {
  const MobileApiException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => code == null ? message : '$code: $message';
}

class AnythingLlmMobileApi implements PairingApi, WorkspaceApi, ChatApi {
  AnythingLlmMobileApi({
    http.Client? client,
    String? baseUrl,
    String? deviceToken,
    SseClient? sseClient,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl,
        _deviceToken = deviceToken,
        _sseClient = sseClient ?? SseClient();

  final http.Client _client;
  final SseClient _sseClient;
  String? _baseUrl;
  String? _deviceToken;

  void configure({required String baseUrl, required String deviceToken}) {
    _baseUrl = baseUrl;
    _deviceToken = deviceToken;
  }

  Future<MobileConnection> registerDevice(
    Uri connectionUrl,
    String deviceName,
    String deviceOs,
  ) async {
    final tempToken = connectionUrl.queryParameters['t'];
    if (tempToken == null || tempToken.isEmpty) {
      throw const MobileApiException(
        'Connection URL is missing a registration token',
        code: 'missing_registration_token',
      );
    }

    final baseUrl = connectionUrl.toString().split('?').first;
    final response = await _client.post(
      Uri.parse('$baseUrl/register'),
      headers: {
        'Authorization': 'Bearer $tempToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'deviceOs': deviceOs,
        'deviceName': deviceName,
      }),
    );
    final json = _decode(response);
    if (response.statusCode >= 400) {
      throw MobileApiException(
        json['error'] as String? ?? 'Registration failed',
        code: json['code'] as String?,
      );
    }
    final connection = MobileConnection.fromJson({
      'baseUrl': baseUrl,
      'deviceToken': json['token'],
      'platform': json['platform'],
    });
    configure(baseUrl: connection.baseUrl, deviceToken: connection.deviceToken);
    return connection;
  }

  @override
  Future<PairingRegistration> register(
    Uri url,
    String deviceName,
    String deviceOs,
  ) async {
    final connection = await registerDevice(url, deviceName, deviceOs);
    return PairingRegistration(
      baseUrl: connection.baseUrl,
      deviceToken: connection.deviceToken,
      platform: connection.platform,
    );
  }

  @override
  Future<bool> authenticate(String baseUrl, String deviceToken) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/auth'),
      headers: {'x-anythingllm-mobile-device-token': deviceToken},
    );
    if (response.statusCode == 200) return true;
    final json = _decode(response);
    throw MobileApiException(
      json['error'] as String? ?? 'Authentication failed',
      code: json['code'] as String?,
    );
  }

  @override
  Future<Map<String, dynamic>> sendCommand(
    String command,
    Map<String, dynamic> body,
  ) async {
    final baseUrl = _requireBaseUrl();
    final deviceToken = _requireDeviceToken();
    final response = await _client.post(
      Uri.parse('$baseUrl/send/$command'),
      headers: {
        'x-anythingllm-mobile-device-token': deviceToken,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
    final json = _decode(response);
    if (response.statusCode >= 400) {
      throw MobileApiException(
        json['error'] as String? ?? 'Command failed',
        code: json['code'] as String?,
      );
    }
    return json;
  }

  Future<Map<String, dynamic>> sendCommandWithCredentials(
    String baseUrl,
    String deviceToken,
    String command,
    Map<String, dynamic> body,
  ) async {
    configure(baseUrl: baseUrl, deviceToken: deviceToken);
    return sendCommand(command, body);
  }

  @override
  Stream<String> streamChat({
    required String workspaceSlug,
    required String? threadSlug,
    required String message,
  }) async* {
    final baseUrl = _requireBaseUrl();
    final deviceToken = _requireDeviceToken();
    final request = http.Request(
      'POST',
      Uri.parse('$baseUrl/send/stream-chat'),
    )
      ..headers.addAll({
        'x-anythingllm-mobile-device-token': deviceToken,
        'Content-Type': 'application/json',
      })
      ..body = jsonEncode({
        'workspaceSlug': workspaceSlug,
        if (threadSlug != null) 'threadSlug': threadSlug,
        'message': message,
      });

    final response = await _client.send(request);
    if (response.statusCode >= 400) {
      final body = await response.stream.bytesToString();
      final json = body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(body) as Map<String, dynamic>;
      throw MobileApiException(
        json['error'] as String? ?? 'Chat stream failed',
        code: json['code'] as String?,
      );
    }

    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    yield* _sseClient.parseLines(lines);
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.body.isEmpty) return <String, dynamic>{};
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  String _requireBaseUrl() {
    final baseUrl = _baseUrl;
    if (baseUrl == null || baseUrl.isEmpty) {
      throw const MobileApiException('Mobile API base URL is not configured');
    }
    return baseUrl;
  }

  String _requireDeviceToken() {
    final deviceToken = _deviceToken;
    if (deviceToken == null || deviceToken.isEmpty) {
      throw const MobileApiException('Mobile device token is not configured');
    }
    return deviceToken;
  }
}
