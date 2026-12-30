import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:remotify_ir/features/generation/data/anthropic_config.dart';
import 'package:remotify_ir/features/generation/data/gateway_config.dart';
import 'package:remotify_ir/features/generation/data/play_integrity.dart';
import 'package:remotify_ir/features/generation/domain/free_quota.dart';
import 'package:remotify_ir/features/generation/domain/generation_failure.dart';

/// A route couldn't prove that a request may be sent.
class RouteAuthException implements Exception {
  const RouteAuthException(this.failure, this.detail);

  final GenerationFailure failure;

  final String detail;

  @override
  String toString() => 'RouteAuthException($failure, $detail)';
}

/// Where a generation goes and what a refusal from there means. Both routes
/// speak the Anthropic Messages API.
sealed class GenerationRoute {
  const GenerationRoute();

  Uri get uri;

  /// The headers for sending exactly [body]. Never log them.
  Future<Map<String, String>> headers(Uint8List body);

  GenerationFailure failureFor(int status, Object? body);

  void observe(Map<String, String> headers) {}

  void warmUp() {}
}

/// Straight to Anthropic, billed to the user's own key.
final class OwnKeyRoute extends GenerationRoute {
  const OwnKeyRoute(this._apiKey);

  static final Uri _messagesUri = Uri.parse(anthropicMessagesUrl);

  final String _apiKey;

  @override
  Uri get uri => _messagesUri;

  @override
  Future<Map<String, String>> headers(Uint8List body) async =>
      anthropicAuthHeaders(_apiKey);

  @override
  GenerationFailure failureFor(int status, Object? body) => switch (status) {
    _ when isAnthropicAuthRejection(status) => GenerationFailure.keyRejected,
    402 => GenerationFailure.noCredit,
    429 when _isSpendLimit(body) => GenerationFailure.noCredit,
    429 => GenerationFailure.rateLimited,
    _ => GenerationFailure.httpError,
  };

  static bool _isSpendLimit(Object? body) {
    if (body case {'error': {'details': {'error_code': final String code}}}) {
      return code.endsWith('spend_limit_reached');
    }
    return false;
  }
}

/// Through the Gateway, which holds the shared key and counts the Free Quota.
final class GatewayRoute extends GenerationRoute {
  GatewayRoute(this._integrity);

  static final Uri _messagesUri = Uri.parse(gatewayMessagesUrl);

  final PlayIntegrity _integrity;

  final _quotaReports = StreamController<FreeQuota>.broadcast();

  Stream<FreeQuota> get quotaReports => _quotaReports.stream;

  void dispose() => _quotaReports.close();

  @override
  Uri get uri => _messagesUri;

  /// Prepares Play Integrity, which takes seconds on first use.
  @override
  void warmUp() => unawaited(_integrity.prepare());

  @override
  Future<Map<String, String>> headers(Uint8List body) async {
    try {
      final deviceId = await _integrity.deviceId();
      return {
        'anthropic-version': anthropicApiVersion,
        gatewayDeviceIdHeader: deviceId,
        gatewayIntegrityTokenHeader: await _integrity.token(
          _requestHash(deviceId, body),
        ),
      };
    } on PlayIntegrityException catch (e) {
      throw RouteAuthException(
        e.isTransient
            ? GenerationFailure.network
            : GenerationFailure.integrityFailed,
        '$e',
      );
    }
  }

  /// Binds the token to this device and body; the Gateway computes the same.
  static String _requestHash(String deviceId, Uint8List body) {
    return sha256.convert([...utf8.encode('$deviceId\n'), ...body]).toString();
  }

  @override
  GenerationFailure failureFor(int status, Object? body) =>
      switch (anthropicErrorType(body)) {
        'free_quota_exhausted' => GenerationFailure.freeQuotaUsed,
        'integrity_failed' => GenerationFailure.integrityFailed,
        'gateway_unavailable' => GenerationFailure.gatewayUnavailable,
        _ when status == 429 => GenerationFailure.rateLimited,
        _ => GenerationFailure.httpError,
      };

  @override
  void observe(Map<String, String> headers) {
    final quota = FreeQuota.tryParse(
      headers[gatewayQuotaLimitHeader],
      headers[gatewayQuotaLeftHeader],
      headers[gatewayQuotaResetHeader],
    );
    if (quota != null) _quotaReports.add(quota);
  }
}
