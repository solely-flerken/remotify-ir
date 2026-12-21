import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/remotes/data/remote_repository.dart';
import 'package:remotify_ir/features/remotes/data/remote_store.dart';
import 'package:remotify_ir/features/remotes/data/remote_transfer.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';

final remoteStoreProvider = Provider<RemoteStore>((ref) => RemoteStore());

final remoteRepositoryProvider = Provider<RemoteRepository>((ref) {
  final repo = RemoteRepository(
    ref.watch(remoteStoreProvider),
    defaultNameBase: () =>
        appLocalizationsFor(ref.read(settingsProvider).locale)
            .commonDefaultRemoteName,
    defaultNameBases: {
      for (final locale in AppLocalizations.supportedLocales)
        lookupAppLocalizations(locale).commonDefaultRemoteName,
    },
  );
  ref.onDispose(repo.dispose);
  return repo;
});

final remoteTransferProvider = Provider<RemoteTransfer>(
  (ref) => RemoteTransfer(ref.watch(remoteRepositoryProvider)),
);

final remotesProvider = StreamProvider<List<Remote>>(
  (ref) => ref.watch(remoteRepositoryProvider).watchAll(),
);

final remoteProvider = StreamProvider.autoDispose.family<Remote?, String>(
  (ref, id) => ref.watch(remoteRepositoryProvider).watch(id),
);
