import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/debug/debug_providers.dart';
import 'package:remotify_ir/features/debug/presentation/fake_hardware_section.dart';
import 'package:remotify_ir/features/debug/presentation/remote_preview_section.dart';
import 'package:remotify_ir/features/debug/presentation/storage_section.dart';
import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';
import 'package:remotify_ir/features/hardware/ir_blaster_provider.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';

String _preview(IrPattern p) {
  final head = p.pulses.take(8).join(' ');
  return p.pulses.length > 8 ? '$head …' : head;
}

class DebugScreen extends ConsumerWidget {
  const DebugScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final mono = MonoTextTheme.of(context);
    final cs = theme.colorScheme;

    final blasterInfo = ref.watch(irBlasterInfoProvider);
    final stateAsync = ref.watch(receiverStateProvider);
    final receiver = ref.read(receiverProvider);
    final log = ref.watch(patternLogProvider);
    final last = log.last;

    final connState = stateAsync.value;
    final connected = connState == ReceiverConnectionState.connected;
    final connecting = connState == ReceiverConnectionState.connecting;
    final hello = receiver.hello;
    final lastError = receiver.lastError;

    return Scaffold(
      appBar: AppBar(title: const Text('Debug')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (fakeHardware) ...[
            const FakeHardwareSection(),
            const SizedBox(height: 24),
          ],
          Text('IR Blaster', style: text.labelLarge),
          const SizedBox(height: 8),
          blasterInfo.when(
            data: (info) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emitter: ${info.hasEmitter ? 'yes' : 'no'}',
                  style: text.bodyMedium,
                ),
                for (final r in info.ranges)
                  Text('${r.$1}–${r.$2} Hz', style: mono.body),
              ],
            ),
            loading: () => Text('Loading…', style: text.bodySmall),
            error: (e, _) => Text(
              e.toString(),
              style: text.bodyMedium?.copyWith(color: cs.error),
            ),
          ),
          const SizedBox(height: 24),
          const StorageSection(),
          const SizedBox(height: 24),
          const RemotePreviewSection(),
          const SizedBox(height: 24),
          Text('Receiver', style: text.labelLarge),
          const SizedBox(height: 8),
          stateAsync.when(
            data: (s) => Text('State: ${s.name}', style: text.bodyMedium),
            loading: () => Text('Loading…', style: text.bodySmall),
            error: (e, _) => Text(
              e.toString(),
              style: text.bodyMedium?.copyWith(color: cs.error),
            ),
          ),
          if (hello != null)
            Text(
              hello.firmware == null
                  ? hello.name
                  : '${hello.name} · ${hello.firmware}',
              style: text.bodySmall,
            ),
          if (lastError != null)
            Text(
              lastError.toString(),
              style: text.bodyMedium?.copyWith(color: cs.error),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: connecting
                  ? null
                  : () async {
                      if (connected) await receiver.disconnect();
                      await receiver.connect();
                    },
              child: Text(connected ? 'Reconnect' : 'Connect'),
            ),
          ),
          const SizedBox(height: 24),
          Text('Patterns', style: text.labelLarge),
          const SizedBox(height: 8),
          Text('Received: ${log.count}', style: text.bodyMedium),
          if (last != null) ...[
            Text('${last.pulses.length} entries', style: text.bodySmall),
            Text(_preview(last), style: mono.body),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: last == null ? null : () => _send(context, ref, last),
              child: const Text('Send last'),
            ),
          ),
          const SizedBox(height: 24),
          Text('Recent', style: text.labelLarge),
          for (final p in log.recent)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${p.pulses.length} entries', style: text.bodyMedium),
              subtitle: Text(_preview(p), style: mono.body),
              onTap: () => _send(context, ref, p),
            ),
        ],
      ),
    );
  }

  Future<void> _send(BuildContext context, WidgetRef ref, IrPattern p) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(irBlasterProvider).transmit(p.pulses);
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Sent ${p.pulses.length} entries')),
      );
    } on IrBlasterException catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(e.message ?? e.error.name)),
      );
    }
  }
}
