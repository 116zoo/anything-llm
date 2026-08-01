class WorkspaceSummary {
  const WorkspaceSummary({
    required this.name,
    required this.slug,
    required this.threadCount,
    required this.chatCount,
    required this.platform,
  });

  final String name;
  final String slug;
  final int threadCount;
  final int chatCount;
  final String platform;

  factory WorkspaceSummary.fromJson(Map<String, dynamic> json) {
    return WorkspaceSummary(
      name: json['name'] as String,
      slug: json['slug'] as String,
      threadCount: json['threadCount'] as int? ?? 0,
      chatCount: json['chatCount'] as int? ?? 0,
      platform: json['platform'] as String? ?? 'server',
    );
  }
}
