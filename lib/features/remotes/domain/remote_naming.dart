/// Default naming for new remotes.
abstract final class RemoteNaming {
  static final RegExp _pattern = RegExp(r'^Remote (\d+)$');

  /// Returns "Remote N" where N is one above the highest existing "Remote N".
  ///
  /// Gaps are not reused, so names never repeat after a delete. AI-suggested
  /// names never match the pattern and are left alone.
  static String nextDefaultName(Iterable<String> existingNames) {
    var max = 0;
    for (final name in existingNames) {
      final match = _pattern.firstMatch(name.trim());
      if (match == null) continue;
      final n = int.tryParse(match.group(1)!);
      if (n == null) continue;
      if (n > max) max = n;
    }
    return 'Remote ${max + 1}';
  }
}
