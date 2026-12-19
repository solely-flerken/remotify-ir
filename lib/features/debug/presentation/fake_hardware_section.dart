import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/debug/debug_providers.dart';
import 'package:remotify_ir/features/hardware/ir_blaster_provider.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';

class FakeHardwareSection extends ConsumerWidget {
  const FakeHardwareSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final mono = MonoTextTheme.of(context);

    ref.watch(receiverStateProvider);
    final receiver = ref.read(fakeReceiverProvider);
    final blaster = ref.read(fakeIrBlasterProvider);
    final lastSent = ref.watch(fakeLastSentProvider).value;

    void notConnectedIf(bool ok) {
      if (ok) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Receiver not connected')));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fake hardware', style: text.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: receiver.plugged ? receiver.unplug : receiver.plug,
              child: Text(receiver.plugged ? 'Unplug' : 'Plug'),
            ),
            OutlinedButton(
              onPressed: receiver.simulateError,
              child: const Text('Simulate error'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var n = 1; n <= 8; n++)
              OutlinedButton(
                onPressed: () => notConnectedIf(receiver.simulatePress(n)),
                child: Text('$n'),
              ),
            OutlinedButton(
              onPressed: () async =>
                  notConnectedIf(await receiver.simulateBurst(1)),
              child: const Text('Burst 1'),
            ),
            OutlinedButton(
              onPressed: () => notConnectedIf(receiver.simulateRepeat()),
              child: const Text('Repeat frame'),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('IR emitter'),
          value: ref.watch(irBlasterInfoProvider).value?.hasEmitter ?? true,
          onChanged: (v) {
            blaster.hasEmitter = v;
            ref.invalidate(irBlasterInfoProvider);
          },
        ),
        Text('Sent: ${blaster.sentCount}', style: text.bodyMedium),
        if (lastSent != null) ...[
          Text('${lastSent.pulses.length} entries', style: text.bodySmall),
          Text(
            lastSent.pulses.length > 8
                ? '${lastSent.pulses.take(8).join(' ')} …'
                : lastSent.pulses.join(' '),
            style: mono.body,
          ),
        ],
      ],
    );
  }
}
