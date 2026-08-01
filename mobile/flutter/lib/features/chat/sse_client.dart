class SseClient {
  Stream<String> parseLines(Stream<String> lines) async* {
    final buffer = StringBuffer();
    await for (final line in lines) {
      if (line.isEmpty) {
        if (buffer.isNotEmpty) {
          yield buffer.toString();
          buffer.clear();
        }
        continue;
      }
      if (line.startsWith('data:')) {
        if (buffer.isNotEmpty) buffer.write('\n');
        buffer.write(line.substring(5).trimLeft());
      }
    }
    if (buffer.isNotEmpty) yield buffer.toString();
  }
}
