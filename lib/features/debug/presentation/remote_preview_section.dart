import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/shared/widgets/label_glyph.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_view.dart';

final _designSample = Remote.create(
  name: 'Design sample',
  components: [
    Component.create(ComponentType.power, x: 0, y: 0),
    Component.create(
      ComponentType.single,
      x: 5,
      y: 0,
      shape: ButtonShape.circle,
      labels: [Label.none],
    ),
    Component.create(ComponentType.numberPad, x: 0, y: 1, w: 6, h: 4),
    Component.create(ComponentType.single, x: 0, y: 5, labels: [Label.back]),
    Component.create(
      ComponentType.single,
      x: 2,
      y: 5,
      w: 2,
      h: 1,
      shape: ButtonShape.pill,
      labels: [Label.home],
    ),
    Component.create(ComponentType.single, x: 5, y: 5, labels: [Label.menu]),
    Component.create(ComponentType.rocker, x: 0, y: 6, w: 1, h: 3),
    Component.create(ComponentType.dPad, x: 1, y: 6, w: 4, h: 3),
    Component.create(
      ComponentType.rocker,
      x: 5,
      y: 6,
      w: 1,
      h: 3,
      labels: [Label.chUp, Label.chDown],
    ),
    Component.create(ComponentType.colorRow, x: 0, y: 9, w: 6, h: 1),
  ],
);

class RemotePreviewSection extends ConsumerWidget {
  const RemotePreviewSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final stored = ref.watch(remotesProvider).value;
    final first = (stored == null || stored.isEmpty) ? null : stored.first;

    void onTap(RemoteButton b) {
      final name = LabelGlyph.semanticLabel(b.label);
      final detail = b.pattern == null
          ? 'unmapped'
          : '${b.pattern!.pulses.length} entries';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$name · $detail')));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Remote preview', style: text.labelLarge),
        const SizedBox(height: 8),
        Center(
          child: RemoteView(remote: _designSample, onButtonTap: onTap),
        ),
        if (first != null) ...[
          const SizedBox(height: 16),
          Text('First stored remote', style: text.labelLarge),
          const SizedBox(height: 8),
          Center(
            child: RemoteView(remote: first, onButtonTap: onTap),
          ),
        ],
      ],
    );
  }
}
