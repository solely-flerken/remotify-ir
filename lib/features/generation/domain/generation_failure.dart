/// Why Remote Generation failed. Every kind shows the same message to the
/// user ("Couldn't read this remote"); the kind exists for debug logs.
enum GenerationFailure {
  /// The picked photo couldn't be decoded (e.g. HEIC, corrupt or not an
  /// image) or re-encoded as JPEG.
  unreadableImage,

  /// No API key compiled in (ANTHROPIC_API_KEY dart-define missing).
  missingApiKey,

  /// Socket, TLS or other client-side transport error.
  network,

  /// No response within the request timeout.
  timeout,

  /// Non-2xx response.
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
