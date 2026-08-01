import '../../models/mobile_connection.dart';

enum PairingState { idle, registering, waitingApproval, approved, failed }

class PairingRegistration {
  const PairingRegistration({
    required this.baseUrl,
    required this.deviceToken,
    required this.platform,
  });

  final String baseUrl;
  final String deviceToken;
  final String platform;
}

abstract class PairingApi {
  Future<PairingRegistration> register(
    Uri url,
    String deviceName,
    String deviceOs,
  );

  Future<bool> authenticate(String baseUrl, String deviceToken);
}

abstract class DeviceTokenStore {
  Future<void> saveToken(String token);
}

abstract class MobileConnectionStore {
  Future<void> saveBaseUrl(String baseUrl);
  Future<void> saveDeviceName(String deviceName);
}

class PairingController {
  PairingController({
    required PairingApi api,
    DeviceTokenStore? deviceStore,
    MobileConnectionStore? connectionStore,
  })  : _api = api,
        _deviceStore = deviceStore,
        _connectionStore = connectionStore;

  final PairingApi _api;
  final DeviceTokenStore? _deviceStore;
  final MobileConnectionStore? _connectionStore;
  PairingState state = PairingState.idle;
  MobileConnection? connection;
  String? errorMessage;

  Future<void> registerFromUrl(String rawUrl, String deviceName) async {
    state = PairingState.registering;
    errorMessage = null;
    try {
      final url = Uri.parse(rawUrl.trim());
      final token = url.queryParameters['t'];
      if (token == null || token.isEmpty) {
        throw const FormatException(
          'Connection URL is missing a registration token',
        );
      }
      final registration = await _api.register(url, deviceName, 'ios');
      connection = MobileConnection(
        baseUrl: registration.baseUrl,
        deviceToken: registration.deviceToken,
        platform: registration.platform,
      );
      await _deviceStore?.saveToken(registration.deviceToken);
      await _connectionStore?.saveBaseUrl(registration.baseUrl);
      await _connectionStore?.saveDeviceName(deviceName);
      state = PairingState.waitingApproval;
    } catch (error) {
      state = PairingState.failed;
      errorMessage = error.toString();
    }
  }

  Future<bool> checkApproval() async {
    final current = connection;
    if (current == null) return false;
    final approved = await _api.authenticate(
      current.baseUrl,
      current.deviceToken,
    );
    state = approved ? PairingState.approved : PairingState.waitingApproval;
    return approved;
  }
}
