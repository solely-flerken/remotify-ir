import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:remotify_ir/features/generation/data/anthropic_config.dart';

enum ApiKeyCheck {
  /// Anthropic accepted the key.
  accepted,

  /// Anthropic refused the key.
  rejected,

  /// No verdict: offline, timeout or an unexpected status.
  unchecked,
}

/// Asks Anthropic whether a key works, with a request that costs nothing.
///
/// Never logs headers or the API key.
class ApiKeyChecker {
  ApiKeyChecker({http.Client? client}) : _client = client ?? http.Client();

  static final Uri _uri = Uri.parse(anthropicModelsUrl);

  /// Anything else can't be sent in a header, so it can't be a key.
  static final RegExp _headerSafe = RegExp(r'^[\x21-\x7E]+$');

  final http.Client _client;

  void dispose() => _client.close();

  Future<ApiKeyCheck> check(String key) async {
    if (!_headerSafe.hasMatch(key)) return ApiKeyCheck.rejected;
    try {
      final response = await _client
          .get(_uri, headers: anthropicAuthHeaders(key))
          .timeout(anthropicCheckTimeout);
      _log('HTTP ${response.statusCode}');
      return switch (response.statusCode) {
        200 => ApiKeyCheck.accepted,
        final status when isAnthropicAuthRejection(status) =>
          ApiKeyCheck.rejected,
        _ => ApiKeyCheck.unchecked,
      };
    } on Exception catch (e) {
      // Only the type: a message could quote the request headers.
      _log('${e.runtimeType}');
      return ApiKeyCheck.unchecked;
    }
  }

  static void _log(String m) {
    if (kDebugMode) debugPrint('ApiKeyChecker: $m');
  }
}
