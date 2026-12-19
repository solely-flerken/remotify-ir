/// Returns [items] sorted in reading order: top to bottom by [y], then left to
/// right by [x]. The sort is stable; equal positions keep their input order.
List<T> sortByReadingOrder<T>(
  Iterable<T> items, {
  required int Function(T) x,
  required int Function(T) y,
}) {
  final list = items.toList();
  final indices = List<int>.generate(list.length, (i) => i);
  indices.sort((a, b) {
    final dy = y(list[a]).compareTo(y(list[b]));
    if (dy != 0) return dy;
    final dx = x(list[a]).compareTo(x(list[b]));
    if (dx != 0) return dx;
    return a.compareTo(b);
  });
  return [for (final i in indices) list[i]];
}
