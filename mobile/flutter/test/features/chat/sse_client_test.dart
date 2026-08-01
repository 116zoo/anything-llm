import 'package:flutter_test/flutter_test.dart';
import 'package:anythingllm_mobile/features/chat/sse_client.dart';

void main() {
  test('parseLines emits data payloads from SSE lines', () async {
    final client = SseClient();
    final events = client.parseLines(Stream.fromIterable([
      'event: message',
      'data: Hello',
      '',
      'data: world',
      '',
    ]));

    expect(await events.toList(), ['Hello', 'world']);
  });
}
