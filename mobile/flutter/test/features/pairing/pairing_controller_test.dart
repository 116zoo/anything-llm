import 'package:flutter_test/flutter_test.dart';
import 'package:anythingllm_mobile/features/pairing/pairing_controller.dart';

class FakePairingApi implements PairingApi {
  var registered = false;
  var approved = false;

  @override
  Future<PairingRegistration> register(
    Uri url,
    String deviceName,
    String deviceOs,
  ) async {
    registered = true;
    return const PairingRegistration(
      baseUrl: 'https://llm.example.com/api/mobile',
      deviceToken: 'device-token',
      platform: 'server',
    );
  }

  @override
  Future<bool> authenticate(String baseUrl, String deviceToken) async {
    return approved;
  }
}

class FakeDeviceTokenStore implements DeviceTokenStore {
  String? savedToken;

  @override
  Future<void> saveToken(String token) async {
    savedToken = token;
  }
}

class FakeConnectionStore implements MobileConnectionStore {
  String? savedBaseUrl;
  String? savedDeviceName;

  @override
  Future<void> saveBaseUrl(String baseUrl) async {
    savedBaseUrl = baseUrl;
  }

  @override
  Future<void> saveDeviceName(String deviceName) async {
    savedDeviceName = deviceName;
  }
}

void main() {
  test('registerFromUrl stores waiting approval state', () async {
    final api = FakePairingApi();
    final deviceStore = FakeDeviceTokenStore();
    final connectionStore = FakeConnectionStore();
    final controller = PairingController(
      api: api,
      deviceStore: deviceStore,
      connectionStore: connectionStore,
    );

    await controller.registerFromUrl(
      'https://llm.example.com/api/mobile?t=temp123',
      'iPhone',
    );

    expect(api.registered, isTrue);
    expect(controller.state, PairingState.waitingApproval);
    expect(controller.connection?.deviceToken, 'device-token');
    expect(deviceStore.savedToken, 'device-token');
    expect(connectionStore.savedBaseUrl, 'https://llm.example.com/api/mobile');
    expect(connectionStore.savedDeviceName, 'iPhone');
  });

  test('checkApproval moves to approved when server authenticates token', () async {
    final api = FakePairingApi()..approved = true;
    final controller = PairingController(api: api);
    await controller.registerFromUrl(
      'https://llm.example.com/api/mobile?t=temp123',
      'iPhone',
    );

    final approved = await controller.checkApproval();

    expect(approved, isTrue);
    expect(controller.state, PairingState.approved);
  });
}
