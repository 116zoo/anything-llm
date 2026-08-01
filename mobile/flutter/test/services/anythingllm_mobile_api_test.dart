import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:anythingllm_mobile/services/anythingllm_mobile_api.dart';

void main() {
  test('registerDevice posts iOS registration with bearer token', () async {
    final api = AnythingLlmMobileApi(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://llm.example.com/api/mobile/register',
        );
        expect(request.headers['Authorization'], 'Bearer temp123');
        expect(jsonDecode(request.body), {
          'deviceOs': 'ios',
          'deviceName': 'iPhone',
        });
        return http.Response(
          jsonEncode({'token': 'device-token', 'platform': 'server'}),
          200,
        );
      }),
    );

    final result = await api.registerDevice(
      Uri.parse('https://llm.example.com/api/mobile?t=temp123'),
      'iPhone',
      'ios',
    );

    expect(result.deviceToken, 'device-token');
    expect(result.baseUrl, 'https://llm.example.com/api/mobile');
  });

  test('authenticate sends device token header', () async {
    final api = AnythingLlmMobileApi(
      client: MockClient((request) async {
        expect(request.url.toString(), 'https://llm.example.com/api/mobile/auth');
        expect(
          request.headers['x-anythingllm-mobile-device-token'],
          'device-token',
        );
        return http.Response(jsonEncode({'success': true}), 200);
      }),
    );

    expect(
      await api.authenticate(
        'https://llm.example.com/api/mobile',
        'device-token',
      ),
      isTrue,
    );
  });

  test('sendCommand posts configured mobile command', () async {
    final api = AnythingLlmMobileApi(
      baseUrl: 'https://llm.example.com/api/mobile',
      deviceToken: 'device-token',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://llm.example.com/api/mobile/send/workspaces',
        );
        expect(
          request.headers['x-anythingllm-mobile-device-token'],
          'device-token',
        );
        return http.Response(jsonEncode({'workspaces': []}), 200);
      }),
    );

    expect(await api.sendCommand('workspaces', {}), {'workspaces': []});
  });
}
