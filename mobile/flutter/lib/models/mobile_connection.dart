class MobileConnection {
  const MobileConnection({
    required this.baseUrl,
    required this.deviceToken,
    required this.platform,
  });

  final String baseUrl;
  final String deviceToken;
  final String platform;

  factory MobileConnection.fromJson(Map<String, dynamic> json) {
    return MobileConnection(
      baseUrl: json['baseUrl'] as String,
      deviceToken: json['deviceToken'] as String,
      platform: json['platform'] as String? ?? 'server',
    );
  }
}
