class WorkspaceThread {
  const WorkspaceThread({
    required this.id,
    required this.name,
    required this.slug,
  });

  final int id;
  final String name;
  final String slug;

  factory WorkspaceThread.fromJson(Map<String, dynamic> json) {
    return WorkspaceThread(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
    );
  }
}
