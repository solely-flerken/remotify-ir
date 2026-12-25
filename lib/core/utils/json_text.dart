/// [raw] trimmed; null when it isn't a string or is blank.
String? decodeText(Object? raw) {
  if (raw is! String) return null;
  final text = raw.trim();
  return text.isEmpty ? null : text;
}
