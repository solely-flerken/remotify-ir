import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
import 'package:remotify_ir/features/irdb/domain/ir_database.dart';
import 'package:remotify_ir/features/irdb/domain/ir_remote_layout.dart';
import 'package:remotify_ir/features/irdb/irdb_providers.dart';
import 'package:remotify_ir/features/irdb/presentation/device_picker_screen.dart';

/// Starts a new remote from the IR database: the user picks a device, and a
/// draft with its codes opens in the editor, straight over the picker. The
/// editor takes the place of this screen and the new remote screen below it,
/// so leaving it goes back to the remotes list, as for a generated remote.
class NewFromDatabaseScreen extends ConsumerWidget {
  const NewFromDatabaseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      DevicePickerScreen(onPicked: (device) => _open(context, ref, device));

  static Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    IrDevice device,
  ) async {
    // Loaded already: the picker only offers a device once it has the
    // database, which stays loaded.
    final database = await ref.read(irDatabaseProvider.future);
    if (!context.mounted) return;
    ref.read(pendingDraftProvider).set(remoteForDevice(database, device));
    context.goNamed('newRemoteEditor');
  }
}
