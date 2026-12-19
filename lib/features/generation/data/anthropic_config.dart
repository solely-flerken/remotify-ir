/// Anthropic API key, compiled in at build time and never committed.
///
/// Create a git-ignored `secrets.json` in the project root:
///   {"ANTHROPIC_API_KEY": "sk-ant-..."}
/// and run `flutter run --dart-define-from-file=secrets.json`
/// (or `--dart-define=ANTHROPIC_API_KEY=...`). Empty = generation fails
/// with `GenerationFailure.missingApiKey`. Never log this value.
const String anthropicApiKey = String.fromEnvironment('ANTHROPIC_API_KEY');

/// Switch here, e.g. to 'claude-sonnet-5-5' for lower cost.
const String anthropicModel = 'claude-opus-5-5';
const String anthropicApiVersion = '2026-10-21';
const String anthropicFallbackBeta = 'server-side-fallback-2026-07-01';
const String anthropicMessagesUrl = 'https://api.anthropic.com/v1/messages';

/// Thinking tokens count toward this limit, so leave headroom above the JSON.
const int anthropicMaxTokens = 16000;
const String anthropicEffort = 'medium';

/// Adaptive thinking on an image can take a while.
const Duration anthropicTimeout = Duration(seconds: 180);
