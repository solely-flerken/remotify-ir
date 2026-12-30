/// Why Remote Generation failed. [keyRejected], [noCredit], [rateLimited],
/// [freeQuotaUsed], [integrityFailed] and [gatewayUnavailable] have their own
/// message to the user; every other kind shows a generic one and exists for
/// debug logs.
enum GenerationFailure {
  /// The picked photo couldn't be decoded (e.g. HEIC, corrupt or not an
  /// image) or re-encoded as JPEG.
  unreadableImage,

  noRoute,

  /// Socket, TLS or other client-side transport error.
  network,

  /// No response within the request timeout.
  timeout,

  /// The API key wasn't accepted (HTTP 401 or 403).
  keyRejected,

  /// Out of credit (HTTP 402) or over a spend limit (HTTP 429 saying so).
  noCredit,

  /// Too many requests (any other HTTP 429).
  rateLimited,

  freeQuotaUsed,

  /// The app or device failed Play Integrity, or got no token.
  integrityFailed,

  /// The Gateway can't serve anyone, e.g. the shared key is out of credit.
  gatewayUnavailable,

  /// Any other non-2xx response.
  httpError,

  /// The model declined (stop_reason refusal).
  refusal,

  /// Output cut off (stop_reason max_tokens).
  maxTokens,

  /// Any other stop_reason than end_turn.
  unexpectedStop,

  /// The response body isn't a Messages API message.
  malformedResponse,

  /// The model's text isn't JSON in the expected shape.
  malformedOutput,

  /// The output had no usable components (e.g. not a remote in the photo).
  emptyResult,
}
