import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/generation/data/anthropic_config.dart';
import 'package:remotify_ir/features/generation/data/generated_remote_json.dart';
import 'package:remotify_ir/features/generation/data/generation_prompt.dart';
import 'package:remotify_ir/features/generation/domain/generated_remote.dart';
import 'package:remotify_ir/features/generation/domain/generation_failure.dart';
import 'package:remotify_ir/features/generation/domain/remote_generator.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';

/// [RemoteGenerator] backed by the Anthropic Messages API over raw HTTP
/// (there is no official Dart SDK). Uses structured outputs for the JSON.
///
/// Never logs headers, the request body or the API key.
class AnthropicRemoteGenerator implements RemoteGenerator {
  AnthropicRemoteGenerator({
    http.Client? client,
    required this._apiKey,
    this._columns = gridColumns,
  }) : _client = client ?? http.Client();

  static final Uri _uri = Uri.parse(anthropicMessagesUrl);
  static final Map<String, Object?> _schema = buildGenerationSchema();

  final http.Client _client;

  /// Read at the start of each request, so a changed key applies without
  /// rebuilding the generator.
  final String? Function() _apiKey;
  final int _columns;

  void dispose() => _client.close();

  @override
  Future<Result<GeneratedRemote>> generate(Uint8List jpegBytes) =>
      _request(jpegBytes, buildGenerationPrompt(columns: _columns));

  @override
  Future<Result<GeneratedRemote>> refine(
    Uint8List jpegBytes,
    List<Component> current, {
    String? note,
  }) => _request(
    jpegBytes,
    buildRefinePrompt(
      columns: _columns,
      currentLayoutJson: encodeLayoutForPrompt(current),
      note: note,
    ),
  );

  /// Sends the photo with [prompt] and reads the structured reply.
  Future<Result<GeneratedRemote>> _request(
    Uint8List jpegBytes,
    String prompt,
  ) async {
    final apiKey = _apiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return _fail(
        GenerationFailure.missingApiKey,
        'no API key set in Settings',
      );
    }
    final http.Response response;
    try {
      response = await _client
          .post(
            _uri,
            headers: {
              'content-type': 'application/json',
              ...anthropicAuthHeaders(apiKey),
              'anthropic-beta': anthropicFallbackBeta,
            },
            body: jsonEncode(_requestBody(jpegBytes, prompt)),
          )
          .timeout(anthropicTimeout);
    } on TimeoutException {
      return _fail(
        GenerationFailure.timeout,
        'no response after ${anthropicTimeout.inSeconds}s',
      );
    } on http.ClientException catch (e) {
      return _fail(GenerationFailure.network, e.message);
    } on Exception catch (e) {
      return _fail(GenerationFailure.network, '$e');
    }
    final requestId = response.headers['request-id'];
    final body = _decodeJson(response.bodyBytes);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return _fail(
        _httpFailure(response.statusCode, body),
        'HTTP ${response.statusCode} ${_apiError(body)} '
        '(request-id: $requestId)',
      );
    }
    return _readMessage(body, requestId);
  }

  // No temperature/top_p/top_k, no thinking field, no system, no prefill.
  Map<String, Object?> _requestBody(Uint8List jpegBytes, String prompt) => {
    'model': anthropicModel,
    'max_tokens': anthropicMaxTokens,
    'fallbacks': 'default',
    'output_config': {
      'effort': anthropicEffort,
      'format': {'type': 'json_schema', 'schema': _schema},
    },
    'messages': [
      {
        'role': 'user',
        'content': [
          {
            'type': 'image',
            'source': {
              'type': 'base64',
              'media_type': 'image/jpeg',
              'data': base64Encode(jpegBytes),
            },
          },
          {'type': 'text', 'text': prompt},
        ],
      },
    ],
  };

  Result<GeneratedRemote> _readMessage(Object? body, String? requestId) {
    if (body is! Map) {
      return _fail(
        GenerationFailure.malformedResponse,
        'body is not a message (request-id: $requestId)',
      );
    }
    final stopReason = body['stop_reason'];
    switch (stopReason) {
      case 'end_turn':
        break;
      case 'refusal':
        return _fail(
          GenerationFailure.refusal,
          'refused: ${body['stop_details']} (request-id: $requestId)',
        );
      case 'max_tokens':
        return _fail(
          GenerationFailure.maxTokens,
          'hit max_tokens $anthropicMaxTokens (request-id: $requestId)',
        );
      default:
        return _fail(
          GenerationFailure.unexpectedStop,
          'stop_reason $stopReason (request-id: $requestId)',
        );
    }
    final content = body['content'];
    if (content is! List) {
      return _fail(
        GenerationFailure.malformedResponse,
        'no content (request-id: $requestId)',
      );
    }
    // Skip thinking blocks; the JSON is the first non-empty text block.
    String? text;
    for (final block in content) {
      if (block is Map && block['type'] == 'text') {
        final t = block['text'];
        if (t is String && t.trim().isNotEmpty) {
          text = t;
          break;
        }
      }
    }
    if (text == null) {
      return _fail(
        GenerationFailure.malformedOutput,
        'no text block (request-id: $requestId)',
      );
    }
    final Object? output;
    try {
      output = jsonDecode(text);
    } on FormatException catch (e) {
      return _fail(
        GenerationFailure.malformedOutput,
        'text is not JSON: ${e.message}',
      );
    }
    final result = decodeGeneratedRemote(output);
    switch (result) {
      case Ok(:final value):
        _log('ok: $value, model ${body['model']}, usage ${body['usage']}');
      case Err(:final message, :final reason):
        _log('$reason: $message (request-id: $requestId)');
    }
    return result;
  }

  /// Decodes as UTF-8 explicitly: without a charset, http's `body` falls back
  /// to latin1 and would garble non-ASCII names.
  static Object? _decodeJson(Uint8List bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null;
    }
  }

  static GenerationFailure _httpFailure(int status, Object? body) =>
      switch (status) {
        _ when isAnthropicAuthRejection(status) =>
          GenerationFailure.keyRejected,
        402 => GenerationFailure.noCredit,
        429 when _isSpendLimit(body) => GenerationFailure.noCredit,
        429 => GenerationFailure.rateLimited,
        _ => GenerationFailure.httpError,
      };

  /// Whether the error's `details.error_code` names a reached spend limit.
  static bool _isSpendLimit(Object? body) {
    if (body case {'error': {'details': {'error_code': final String code}}}) {
      return code.endsWith('spend_limit_reached');
    }
    return false;
  }

  static String _apiError(Object? body) {
    if (body is Map && body['error'] is Map) {
      final error = body['error'] as Map;
      return '${error['type']}: ${error['message']}';
    }
    return '(no error body)';
  }

  static Err<GeneratedRemote> _fail(GenerationFailure reason, String detail) {
    _log('$reason: $detail');
    return Err(detail, reason: reason);
  }

  static void _log(String m) {
    if (kDebugMode) debugPrint('AnthropicRemoteGenerator: $m');
  }
}
