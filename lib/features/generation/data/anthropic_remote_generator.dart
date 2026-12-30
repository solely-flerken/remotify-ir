import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/generation/data/anthropic_config.dart';
import 'package:remotify_ir/features/generation/data/generated_remote_json.dart';
import 'package:remotify_ir/features/generation/data/generation_prompt.dart';
import 'package:remotify_ir/features/generation/data/generation_route.dart';
import 'package:remotify_ir/features/generation/domain/generated_remote.dart';
import 'package:remotify_ir/features/generation/domain/generation_failure.dart';
import 'package:remotify_ir/features/generation/domain/remote_generator.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';

/// [RemoteGenerator] backed by the Anthropic Messages API over raw HTTP
/// (there is no official Dart SDK), reached directly or through the Gateway as
/// the [GenerationRoute] says. Uses structured outputs for the JSON.
///
/// Never logs headers, the request body or the API key.
class AnthropicRemoteGenerator implements RemoteGenerator {
  AnthropicRemoteGenerator({
    http.Client? client,
    required this._route,
    this._columns = gridColumns,
  }) : _client = client ?? http.Client();

  static final Map<String, Object?> _schema = buildGenerationSchema();

  final http.Client _client;

  /// Read at the start of each request, so a changed key applies without
  /// rebuilding the generator. Null when there is no way to send one.
  final GenerationRoute? Function() _route;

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
    final route = _route();
    if (route == null) {
      return _fail(
        GenerationFailure.noRoute,
        'no API key and no Gateway configured',
      );
    }
    // Encoded once: the Gateway checks a hash of exactly the bytes sent.
    final requestBytes =
        JsonUtf8Encoder().convert(_requestBody(jpegBytes, prompt)) as Uint8List;
    final http.Response response;
    try {
      response = await _client
          .post(
            route.uri,
            headers: {
              'content-type': 'application/json',
              ...await route.headers(requestBytes),
              'anthropic-beta': anthropicFallbackBeta,
            },
            body: requestBytes,
          )
          .timeout(anthropicTimeout);
    } on TimeoutException {
      return _fail(
        GenerationFailure.timeout,
        'no response after ${anthropicTimeout.inSeconds}s',
      );
    } on RouteAuthException catch (e) {
      return _fail(e.failure, e.detail);
    } on http.ClientException catch (e) {
      return _fail(GenerationFailure.network, e.message);
    } on Exception catch (e) {
      return _fail(GenerationFailure.network, '$e');
    }
    route.observe(response.headers);
    final requestId = response.headers['request-id'];
    final body = _decodeJson(response.bodyBytes);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return _fail(
        route.failureFor(response.statusCode, body),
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

  static String _apiError(Object? body) => switch (body) {
    {'error': {'type': final type, 'message': final message}} =>
      '$type: $message',
    _ => '(no error body)',
  };

  /// As UTF-8: http's `body` would fall back to latin1.
  static Object? _decodeJson(Uint8List bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null;
    }
  }

  static Err<GeneratedRemote> _fail(GenerationFailure reason, String detail) {
    _log('$reason: $detail');
    return Err(detail, reason: reason);
  }

  static void _log(String m) {
    if (kDebugMode) debugPrint('AnthropicRemoteGenerator: $m');
  }
}
