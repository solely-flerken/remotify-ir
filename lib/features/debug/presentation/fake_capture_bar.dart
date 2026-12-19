import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/pattern_match.dart';
import 'package:remotify_ir/features/capture/capture_providers.dart';
import 'package:remotify_ir/features/capture/domain/capture_session.dart';
import 'package:remotify_ir/features/hardware/data/nec_frame.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/shared/widgets/label_glyph.dart';

/// Debug-only controls to drive Capture without a Receiver.
///
/// "New signal" always sends a code that no button has yet; "Existing
/// signal" resends a mapped button's signal, to trigger the wrong-press
/// warning.
class FakeCaptureBar extends ConsumerWidget {
  const FakeCaptureBar({super.key, required this.remoteId});

  final String remoteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(captureControllerProvider(remoteId)).value;
    if (s == null) return const SizedBox.shrink();
    final receiver = ref.read(fakeReceiverProvider);
    final mapped = _mappedInOrder(s);
    final code = _unusedCode(mapped);

    void notConnectedIf(bool ok) {
      if (ok) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Receiver not connected')));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The only debug UI on a normal screen, so it says so.
        Text(
          'DEBUG · Fake receiver',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: code == null
                  ? null
                  : () => notConnectedIf(receiver.simulatePress(code)),
              child: const Text('New signal'),
            ),
            MenuAnchor(
              menuChildren: [
                for (final b in mapped)
                  MenuItemButton(
                    onPressed: () => notConnectedIf(
                      receiver.simulatePattern(b.pattern!.pulses),
                    ),
                    child: Text(
                      'Button ${s.numberOf(b.id)} · '
                      '${LabelGlyph.semanticLabel(b.label)}',
                    ),
                  ),
              ],
              builder: (context, controller, _) => OutlinedButton(
                onPressed: mapped.isEmpty
                    ? null
                    : () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                child: const Text('Existing signal ▾'),
              ),
            ),
            OutlinedButton(
              onPressed: () => notConnectedIf(receiver.simulateRepeat()),
              child: const Text('Repeat'),
            ),
            OutlinedButton(
              onPressed: code == null
                  ? null
                  : () async =>
                        notConnectedIf(await receiver.simulateBurst(code)),
              child: const Text('Burst'),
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

  /// Buttons that have a signal, in Button Number order.
  static List<RemoteButton> _mappedInOrder(CaptureSession s) {
    final byId = {for (final b in s.remote.allButtons) b.id: b};
    return [
      for (final id in s.order)
        if (byId[id]?.pattern != null) byId[id]!,
    ];
  }

  /// First NEC command whose frame matches no mapped button's signal, so the
  /// press can never be a wrong press. Null only if all 256 are taken.
  static int? _unusedCode(List<RemoteButton> mapped) {
    for (var c = 0; c < 256; c++) {
      final frame = necFrame(c, jitter: 0);
      final taken = mapped.any(
        (b) => PatternMatch.matches(frame, b.pattern!.pulses),
      );
      if (!taken) return c;
    }
    return null;
  }
}
