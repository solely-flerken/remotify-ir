import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/editor/presentation/blank_remote_link.dart';
import 'package:remotify_ir/features/generation/data/image_downscaler.dart';
import 'package:remotify_ir/features/generation/generation_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/inline_alert.dart';
import 'package:remotify_ir/shared/widgets/outline_button.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';
import 'package:remotify_ir/shared/widgets/remote_illustration.dart';

class NewRemoteScreen extends ConsumerStatefulWidget {
  const NewRemoteScreen({super.key});

  @override
  ConsumerState<NewRemoteScreen> createState() => _NewRemoteScreenState();
}

class _NewRemoteScreenState extends ConsumerState<NewRemoteScreen> {
  final _picker = ImagePicker();
  bool _picking = false;
  String? _error;

  Future<void> _pick(ImageSource source) async {
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      // Let the picker shrink and re-encode first (smaller, usually JPEG);
      // downscaleForGeneration still normalises it before upload.
      final file = await _picker.pickImage(
        source: source,
        maxWidth: generationMaxImageEdge.toDouble(),
        maxHeight: generationMaxImageEdge.toDouble(),
        imageQuality: generationJpegQuality,
      );
      if (file == null) return; // Cancelled: stay here, say nothing.
      final bytes = await file.readAsBytes();
      // The picker leaves a copy in the cache dir; the photo is never stored.
      unawaited(_deleteQuietly(file.path));
      if (!mounted) return;
      ref.read(pendingPhotoProvider.notifier).set(bytes);
      context.pushReplacementNamed('generating');
    } on Exception catch (e) {
      // e.g. PlatformException no_available_camera, or an unreadable file.
      if (kDebugMode) debugPrint('new_remote_screen: pick failed: $e');
      if (mounted) {
        setState(
          () => _error = source == ImageSource.camera
              ? context.l10n.newRemoteCameraFailed
              : context.l10n.newRemoteGalleryFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  static Future<void> _deleteQuietly(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException catch (e) {
      if (kDebugMode) debugPrint('new_remote_screen: delete failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final aiAvailable = ref.watch(aiFeaturesAvailableProvider);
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
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const RemoteIllustration(
                              variant: RemoteIllustrationVariant.cameraFrame,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              l10n.newRemotePhotographTitle,
                              style: theme.textTheme.titleMedium!.copyWith(
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.newRemotePhotographHint,
                              style: theme.textTheme.bodySmall!.copyWith(
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                            const Spacer(),
                            if (_error != null) ...[
                              InlineAlert(_error!),
                              const SizedBox(height: 8),
                            ],
                            if (!aiAvailable) ...[
                              HelperText(l10n.newRemoteNeedsApiKey),
                              const SizedBox(height: 8),
                            ],
                            PrimaryButton(
                              label: l10n.newRemoteTakePhoto,
                              icon: Icons.photo_camera_outlined,
                              onPressed: _picking || !aiAvailable
                                  ? null
                                  : () => _pick(ImageSource.camera),
                            ),
                            const SizedBox(height: 10),
                            OutlineButton(
                              label: l10n.newRemoteChooseGallery,
                              icon: Icons.photo_library_outlined,
                              onPressed: _picking || !aiAvailable
                                  ? null
                                  : () => _pick(ImageSource.gallery),
                            ),
                            const SizedBox(height: 10),
                            OutlineButton(
                              label: l10n.newRemoteChooseDatabase,
                              icon: Icons.manage_search,
                              onPressed: _picking
                                  ? null
                                  : () => context.pushNamed('newFromDatabase'),
                            ),
                            const SizedBox(height: 8),
                            const Center(child: BlankRemoteLink()),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
