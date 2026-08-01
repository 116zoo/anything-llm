import 'package:flutter_test/flutter_test.dart';
import 'package:anythingllm_mobile/app/app_shell.dart';

void main() {
  testWidgets('app starts on pairing screen', (tester) async {
    await tester.pumpWidget(const AnythingLlmMobileApp());
    expect(find.text('Pair AnythingLLM'), findsOneWidget);
  });
}
