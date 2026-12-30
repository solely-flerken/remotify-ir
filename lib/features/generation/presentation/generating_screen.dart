import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
import 'package:remotify_ir/features/editor/presentation/blank_remote_link.dart';
import 'package:remotify_ir/features/generation/data/image_downscaler.dart';
import 'package:remotify_ir/features/generation/domain/post_process.dart';
import 'package:remotify_ir/features/generation/generation_providers.dart';
import 'package:remotify_ir/features/generation/presentation/generation_failure_message.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/remote_illustration.dart';
import 'package:remotify_ir/shared/widgets/status_line.dart';

/// Remote Generation: turns the pending photo into an unsaved draft and
/// hands it to the editor. On failure it stops and says so; there is no
/// retry. Closing it while generating drops the result.
class GeneratingScreen extends ConsumerStatefulWidget {
  const GeneratingScreen({super.key});

  @override
  ConsumerState<GeneratingScreen> createState() => _GeneratingScreenState();
}

/// Shortest time the working state stays on screen, so the user can see
/// that something happened even when the result comes back instantly.
const Duration _minimumWorkingTime = Duration(milliseconds: 500);

class _GeneratingScreenState extends ConsumerState<GeneratingScreen> {
  /// Set once generation failed; its reason picks the message.
  Err<Object?>? _failure;

  @override
  void initState() {
    super.initState();
    // take() changes provider state, which isn't allowed during initState.
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (!mounted) return;
    final elapsed = Stopwatch()..start();
    final photo = ref.read(pendingPhotoProvider.notifier).take();
    Result<({Remote draft, Uint8List photo})>? result;
    try {
      result = photo == null
          ? const Err('no pending photo')
          : await _generate(photo);
    } on Exception catch (e) {
      // e.g. the repository failing to load existing remotes for the name.
      result = Err('$e');
    }
    // A very fast outcome would flash past; hold "Finding buttons…" for at
    // least [_minimumWorkingTime]. Slower outcomes aren't delayed.
    final remaining = _minimumWorkingTime - elapsed.elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
    // Null or unmounted: the user left; ignore the result, don't navigate.
    if (result == null || !mounted) return;
    switch (result) {
      case Ok(:final value):
        ref.read(pendingDraftProvider).set(value.draft, photo: value.photo);
        context.goNamed('newRemoteEditor');
      case Err():
        _fail(result);
    }
  }

  /// Photo -> unsaved draft. Returns null as soon as the screen is gone,
  /// so a closed screen doesn't start the (paid) model call. The draft comes
  /// with the downscaled photo, for refining.
  Future<Result<({Remote draft, Uint8List photo})>?> _generate(
    Uint8List photo,
  ) async {
    final jpeg = await downscaleForGeneration(photo);
    if (!mounted) return null;
    final Uint8List bytes;
    switch (jpeg) {
      case Ok(:final value):
        bytes = value;
      case Err(:final message, :final reason):
        return Err(message, reason: reason);
    }

    final generated = await ref.read(remoteGeneratorProvider).generate(bytes);
    if (!mounted) return null;
    switch (generated) {
      case Ok(:final value):
        switch (postProcessComponents(value.components)) {
          case Ok(value: final components):
            final draft = await ref
                .read(remoteRepositoryProvider)
                .newDraft(
                  // Empty suggestion -> default "Remote N".
                  name: value.name.isEmpty ? null : value.name,
                  components: components,
                  brand: value.brand,
                  model: value.model,
                  deviceType: value.deviceType,
                );
            return Ok((draft: draft, photo: bytes));
          case Err(:final message, :final reason):
            return Err(message, reason: reason);
        }
      case Err(:final message, :final reason):
        return Err(message, reason: reason);
    }
  }

  void _fail(Err<Object?> err) {
    if (kDebugMode) {
      debugPrint(
        'generating_screen: failed '
        '(${err.reason?.name ?? 'unknown'}): ${err.message}',
      );
    }
    setState(() => _failure = err);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final failure = _failure;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: l10n.commonNewRemote,
              leading: IconButton(
                icon: const Icon(Icons.close),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: context.pop,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RemoteIllustration(
                      variant: failure != null
                          ? RemoteIllustrationVariant.photo
                          : RemoteIllustrationVariant.scanning,
                    ),
                    const SizedBox(height: 24),
                    if (failure != null)
                      StatusLine(
                        text: generationFailureMessage(
                          l10n,
                          failure.reason,
                          fallback: l10n.generatingReadFailed,
                        ),
                        color: theme.colorScheme.error,
                        textColor: theme.colorScheme.error,
                        announce: true,
                      )
                    else
                      StatusLine(
                        text: l10n.generatingFindingButtons,
                        color: theme.colorScheme.error,
                        pulse: true,
                      ),
                    const Spacer(),
                    const Center(child: BlankRemoteLink()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
