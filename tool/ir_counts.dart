extension Counts<K extends Object> on Map<K, int> {
  void increment(K key) => this[key] = (this[key] ?? 0) + 1;

  int get total => values.fold(0, (sum, count) => sum + count);
}

/// Largest first, ties by key.
void writeCounts(
  StringSink out,
  Map<String, int> counts, {
  String indent = '',
  int? take,
  String Function(String key, int count)? format,
}) {
  final sorted = counts.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  for (final MapEntry(:key, :value) in sorted.take(take ?? sorted.length)) {
    out.writeln('$indent${format?.call(key, value) ?? '$key: $value'}');
  }
}
