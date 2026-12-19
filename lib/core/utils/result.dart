sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.message, {this.reason});

  /// Human-readable detail for debug logs; never shown to users.
  final String message;

  /// Optional machine-readable kind of failure (e.g. a `GenerationFailure`).
  final Enum? reason;
}
