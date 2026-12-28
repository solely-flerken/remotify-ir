import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/presentation/new_remote_tile.dart';
import 'package:remotify_ir/features/remotes/presentation/remote_tile.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/blank_tap_region.dart';
import 'package:remotify_ir/shared/widgets/delete_badge.dart';
import 'package:remotify_ir/shared/widgets/delete_mode.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/jiggle.dart';
import 'package:remotify_ir/shared/widgets/status_notice.dart';

class RemotesListScreen extends ConsumerStatefulWidget {
  const RemotesListScreen({super.key});

  @override
  ConsumerState<RemotesListScreen> createState() => _RemotesListScreenState();
}

class _RemotesListScreenState extends ConsumerState<RemotesListScreen> {
  bool _deleting = false;

  final _status = StatusNoticeController();

  @override
  void dispose() {
    _status.dispose();
    super.dispose();
  }

  void _exitDeleting() => setState(() => _deleting = false);

  /// Deletes [remote] at once and offers to undo it for a while.
  void _delete(Remote remote, int count) {
    if (count == 1) _exitDeleting();
    unawaited(ref.read(remoteRepositoryProvider).delete(remote.id));
    final l10n = context.l10n;
    _status.show(
      StatusMessage(
        title: remote.name,
        text: l10n.homeRemoteDeleted,
        action: (label: l10n.commonUndo, onPressed: () => _restore(remote)),
      ),
    );
  }

  /// Saves [remote] again as it was. The list is ordered by creation time,
  /// so it gets its old place back.
  Future<void> _restore(Remote remote) async {
    final l10n = context.l10n;
    try {
      await ref.read(remoteRepositoryProvider).save(remote);
    } on Exception {
      if (!mounted) return;
      _status.show(
        StatusMessage(
          title: l10n.homeRestoreFailedTitle,
          text: l10n.homeRestoreFailed,
          tone: StatusTone.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final remotes = ref.watch(remotesProvider);
    final deleting = _deleting && (remotes.value?.isNotEmpty ?? false);
    return DeleteModeScope(
      active: deleting,
      onExit: _exitDeleting,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: l10n.homeTitle,
                actions: deleting
                    ? [DeleteModeDoneButton(onPressed: _exitDeleting)]
                    : [
                        if (kDebugMode)
                          IconButton(
                            icon: const Icon(Icons.bug_report_outlined),
                            tooltip: 'Debug',
                            constraints: const BoxConstraints.tightFor(
                              width: 44,
                              height: 44,
                            ),
                            onPressed: () => context.pushNamed('debug'),
                          ),
                        IconButton(
                          icon: const Icon(Icons.settings_outlined),
                          tooltip: l10n.settingsTitle,
                          constraints: const BoxConstraints.tightFor(
                            width: 44,
                            height: 44,
                          ),
                          onPressed: () => context.pushNamed('settings'),
                        ),
                      ],
              ),
              StatusNotice(controller: _status),
              Expanded(
                child: remotes.when(
                  data: (list) => GridView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 14, 14, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 2,
                          crossAxisSpacing: 2,
                          mainAxisExtent: 230,
                        ),
                    itemCount: list.length + 1,
                    itemBuilder: (context, i) {
                      const gutter = EdgeInsets.only(top: 10, right: 10);
                      if (i == list.length) {
                        return Padding(
                          padding: gutter,
                          child: NewRemoteTile(
                            onTap: () {
                              setState(() => _deleting = false);
                              context.pushNamed('new');
                            },
                          ),
                        );
                      }
                      final r = list[i];
                      return Jiggle(
                        key: ValueKey(r.id),
                        enabled: deleting,
                        halfPhase: i.isOdd,
                        child: Padding(
                          padding: gutter,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: BlankTapExclude(
                                  child: RemoteTile(
                                    remote: r,
                                    onTap: deleting
                                        ? null
                                        : () => context.pushNamed(
                                            'remote',
                                            pathParameters: {'id': r.id},
                                          ),
                                    onLongPress: deleting
                                        ? null
                                        : () =>
                                              setState(() => _deleting = true),
                                  ),
                                ),
                              ),
                              if (deleting)
                                Positioned(
                                  top: -10,
                                  right: -10,
                                  child: DeleteBadge(
                                    semanticLabel: context.l10n
                                        .commonDeleteLabel(r.name),
                                    onPressed: () => _delete(r, list.length),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.homeLoadFailed,
                          style: theme.textTheme.bodySmall,
                        ),
                        TextButton(
                          onPressed: () => ref.invalidate(remotesProvider),
                          child: Text(l10n.commonRetry),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (deleting)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 32,
                    left: 24,
                    right: 24,
                  ),
                  child: HelperText(l10n.homeDeleteHint),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
