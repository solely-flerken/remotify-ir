class FreeQuota {
  const FreeQuota({
    required this.limit,
    required this.left,
    required this.resetsAt,
  });

  final int limit;

  final int left;

  final DateTime resetsAt;

  bool get isExhausted => left <= 0;

  /// Nothing used yet. Resets when the Gateway does: next month's start, UTC.
  factory FreeQuota.unused(int limit, DateTime now) {
    final utc = now.toUtc();
    return FreeQuota(
      limit: limit,
      left: limit,
      resetsAt: DateTime.utc(utc.year, utc.month + 1),
    );
  }

  static FreeQuota? tryParse(String? limit, String? left, String? resetsAt) =>
      switch ((
        int.tryParse(limit ?? ''),
        int.tryParse(left ?? ''),
        DateTime.tryParse(resetsAt ?? ''),
      )) {
        (final limit?, final left?, final resetsAt?) => FreeQuota(
          limit: limit,
          left: left,
          resetsAt: resetsAt,
        ),
        _ => null,
      };
}
