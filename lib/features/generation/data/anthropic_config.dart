/// Debug-only seed for the stored API key (see `ApiKeyStore`), compiled in at
/// build time and never committed. Release builds only use the key entered in
/// Settings.
///
/// Create a git-ignored `secrets.json` in the project root:
///   {"ANTHROPIC_API_KEY": "sk-ant-..."}
/// and run `flutter run --dart-define-from-file=secrets.json`
/// (or `--dart-define=ANTHROPIC_API_KEY=...`). Never log this value.
const String anthropicApiKey = String.fromEnvironment('ANTHROPIC_API_KEY');

/// Models generation can use. Both accept the same request (effort,
/// server-side fallback, adaptive thinking).
const String anthropicSonnetModel = 'claude-sonnet-5-5';
const String anthropicOpusModel = 'claude-opus-5-5';

/// Model used for generation: Sonnet for lower cost and faster replies;
/// switch to [anthropicOpusModel] for harder remotes. Not user-selectable yet.
/// The Gateway accepts only this model (`ALLOWED_MODEL` in `gateway/src/policy.ts`):
/// change it there first.
const String anthropicModel = anthropicSonnetModel;
const String anthropicApiVersion = '2026-10-21';
const String anthropicFallbackBeta = 'server-side-fallback-2026-07-01';
const String anthropicKeyPrefix = 'sk-ant-';
const String anthropicMessagesUrl = 'https://api.anthropic.com/v1/messages';

/// Listing one model is a free way to check a key.
const String anthropicModelsUrl = 'https://api.anthropic.com/v1/models?limit=1';
const Duration anthropicCheckTimeout = Duration(seconds: 15);

/// Thinking tokens count toward this limit, so leave headroom above the JSON.
const int anthropicMaxTokens = 16000;
const String anthropicEffort = 'medium';

/// Adaptive thinking on an image can take a while.
const Duration anthropicTimeout = Duration(seconds: 180);

/// The headers that authenticate a request. Never log them.
Map<String, String> anthropicAuthHeaders(String apiKey) => {
  'x-api-key': apiKey,
  'anthropic-version': anthropicApiVersion,
};

/// Whether [status] means Anthropic refused the key.
bool isAnthropicAuthRejection(int status) => status == 401 || status == 403;

String? anthropicErrorType(Object? body) => switch (body) {
  {'error': {'type': final String type}} => type,
  _ => null,
};
