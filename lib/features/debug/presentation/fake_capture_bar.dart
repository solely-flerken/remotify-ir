import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/capture/capture_providers.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';

/// Debug-only controls to drive Capture without a Receiver.
class FakeCaptureBar extends ConsumerWidget {
  const FakeCaptureBar({super.key, required this.remoteId});

  final String remoteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(captureControllerProvider(remoteId)).value;
    if (s == null) return const SizedBox.shrink();
    final receiver = ref.read(fakeReceiverProvider);

    void notConnectedIf(bool ok) {
      if (ok) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Receiver not connected')));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fake receiver', style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () =>
                  notConnectedIf(receiver.simulatePress(s.position)),
              child: Text('Press ${s.position}'),
            ),
            OutlinedButton(
              onPressed: () => notConnectedIf(receiver.simulatePress(1)),
              child: const Text('Press 1'),
            ),
            OutlinedButton(
              onPressed: () => notConnectedIf(receiver.simulateRepeat()),
              child: const Text('Repeat'),
            ),
            OutlinedButton(
              onPressed: () async =>
                  notConnectedIf(await receiver.simulateBurst(s.position)),
              child: Text('Burst ${s.position}'),
            ),
            OutlinedButton(
              onPressed: receiver.unplug,
              child: const Text('Unplug'),
            ),
          ],
        ),
      ],
    );
  }
}
