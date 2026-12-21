/// Default naming for new remotes.
abstract final class RemoteNaming {
  /// Returns "[base] N" where N is one above the highest existing "B N" for any
  /// B in [bases] (the default-name word in every app language).
  ///
  /// Gaps are not reused, so names never repeat after a delete. AI-suggested
  /// names never match the pattern and are left alone.
  static String nextDefaultName(
    Iterable<String> existingNames, {
    required String base,
    required Iterable<String> bases,
  }) {
    final pattern = RegExp(
      '^(?:${bases.map(RegExp.escape).join('|')}) (\\d+)\$',
    );
    var max = 0;
    for (final name in existingNames) {
      final match = pattern.firstMatch(name.trim());
      if (match == null) continue;
      final n = int.tryParse(match.group(1)!);
      if (n == null) continue;
      if (n > max) max = n;
    }
    return '$base ${max + 1}';
  }
}
