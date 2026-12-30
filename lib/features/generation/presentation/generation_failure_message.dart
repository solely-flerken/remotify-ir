import 'package:remotify_ir/features/generation/domain/generation_failure.dart';
import 'package:remotify_ir/l10n/l10n.dart';

/// The message for a failed generation or refinement. Only reasons the user
/// can do something about have their own; any other shows [fallback], the
/// screen's generic line.
String generationFailureMessage(
  AppLocalizations l10n,
  Enum? reason, {
  required String fallback,
}) => switch (reason is GenerationFailure ? reason : null) {
  GenerationFailure.keyRejected => l10n.generationKeyRejected,
  GenerationFailure.noCredit => l10n.generationNoCredit,
  GenerationFailure.rateLimited => l10n.generationRateLimited,
  GenerationFailure.freeQuotaUsed => l10n.generationFreeQuotaUsed,
  GenerationFailure.integrityFailed => l10n.generationIntegrityFailed,
  GenerationFailure.gatewayUnavailable => l10n.generationGatewayUnavailable,
  GenerationFailure.unreadableImage ||
  GenerationFailure.noRoute ||
  GenerationFailure.network ||
  GenerationFailure.timeout ||
  GenerationFailure.httpError ||
  GenerationFailure.refusal ||
  GenerationFailure.maxTokens ||
  GenerationFailure.unexpectedStop ||
  GenerationFailure.malformedResponse ||
  GenerationFailure.malformedOutput ||
  GenerationFailure.emptyResult ||
  null => fallback,
};
