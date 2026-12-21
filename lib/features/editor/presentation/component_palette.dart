import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/component_template.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/label_glyph.dart';

typedef PaletteEntry = ({String name, ComponentTemplate template});

PaletteEntry _entry(
  String name,
  ComponentType type, {
  List<Label>? labels,
  int? w,
  int? h,
}) => (name: name, template: (type: type, labels: labels, w: w, h: h));

List<PaletteEntry> _paletteEntries(AppLocalizations l) => [
  _entry(l.editorPaletteButton, ComponentType.single),
  _entry(l.editorPaletteWide, ComponentType.single, w: 2, h: 1),
  _entry(l.labelPower, ComponentType.power),
  _entry(l.editorPaletteNumbers, ComponentType.numberPad),
  _entry(l.editorPaletteDpad, ComponentType.dPad),
  _entry(l.editorPaletteVolume, ComponentType.rocker),
  _entry(
    l.editorPaletteChannel,
    ComponentType.rocker,
    labels: [Label.chUp, Label.chDown],
  ),
  _entry(l.editorPaletteMediaRow, ComponentType.mediaRow),
  _entry(l.editorPaletteTransportRow, ComponentType.transportRow),
  _entry(l.editorPaletteNav, ComponentType.navRow),
  _entry(l.editorPaletteColours, ComponentType.colorRow),
  _entry(l.labelMute, ComponentType.single, labels: [Label.mute]),
  _entry(
    l.editorPaletteSettings,
    ComponentType.single,
    labels: [Label.settings],
  ),
];

/// Horizontal strip of component types that can be added to the grid.
class ComponentPalette extends StatelessWidget {
  const ComponentPalette({super.key, this.onDragStarted});

  final VoidCallback? onDragStarted;

  @override
  Widget build(BuildContext context) {
    final entries = _paletteEntries(context.l10n);
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final e = entries[i];
          return Draggable<ComponentTemplate>(
            data: e.template,
            affinity: Axis.vertical,
            onDragStarted: onDragStarted,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: FractionalTranslation(
              translation: const Offset(-0.5, -0.5),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                child: PaletteTile(entry: e),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: 0.4,
              child: PaletteTile(entry: e),
            ),
            child: PaletteTile(entry: e),
          );
        },
      ),
    );
  }
}

class PaletteTile extends StatelessWidget {
  const PaletteTile({super.key, required this.entry});

  final PaletteEntry entry;

  @override
  Widget build(BuildContext context) {
    final name = entry.name;
    final t = entry.template;
    return SizedBox(
      width: 76,
      height: 80,
      child: Semantics(
        label: name,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (t.type == ComponentType.single &&
                t.labels != null &&
                t.labels!.first != Label.none)
              _LabelledIcon(label: t.labels!.first)
            else
              CustomPaint(
                size: const Size(28, 28),
                painter: _PaletteIconPainter(t, RemoteColors.of(context)),
              ),
            const SizedBox(height: 8),
            Text(name, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _PaletteIconPainter extends CustomPainter {
  _PaletteIconPainter(this.template, this.colors);

  final ComponentTemplate template;
  final RemoteColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    Paint fill(Color c) => Paint()..color = c;
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    RRect rr(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

    switch (template.type) {
      case ComponentType.single:
        if (template.w == 2) {
          canvas.drawRRect(rr(1, 9, 26, 10, 4), fill(colors.buttonFill));
        } else {
          canvas.drawRRect(rr(4, 7, 20, 14, 4), fill(colors.buttonFill));
        }
      case ComponentType.power:
        canvas.drawCircle(const Offset(14, 14), 11, fill(colors.powerFill));
        final p = stroke(colors.onButton, 1.8);
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(14, 14), radius: 5),
          -math.pi / 2 + 0.6,
          2 * math.pi - 1.2,
          false,
          p,
        );
        canvas.drawLine(const Offset(14, 8.5), const Offset(14, 14), p);
      case ComponentType.numberPad:
        final p = fill(colors.buttonFill);
        for (final y in [6.0, 12.0, 18.0]) {
          for (final x in [7.0, 14.0, 21.0]) {
            canvas.drawCircle(Offset(x, y), 2.5, p);
          }
        }
        canvas.drawCircle(const Offset(14, 24), 2.5, p);
      case ComponentType.dPad:
        canvas.drawCircle(const Offset(14, 14), 12, fill(colors.buttonFill));
        canvas.drawCircle(const Offset(14, 14), 4.5, fill(colors.okFill));
      case ComponentType.rocker:
        canvas.drawRRect(rr(9, 1, 10, 26, 5), fill(colors.buttonFill));
        final p = stroke(colors.onButton, 1.5);
        canvas.drawLine(const Offset(12.5, 7), const Offset(15.5, 7), p);
        canvas.drawLine(const Offset(14, 5.5), const Offset(14, 8.5), p);
        canvas.drawLine(const Offset(12.5, 21), const Offset(15.5, 21), p);
      case ComponentType.mediaRow:
      case ComponentType.transportRow:
      case ComponentType.navRow:
        final n = template.type == ComponentType.transportRow ? 4 : 3;
        const gap = 2.0;
        final bw = (26 - (n - 1) * gap) / n;
        for (var i = 0; i < n; i++) {
          canvas.drawRRect(
            rr(1 + i * (bw + gap), 9, bw, 10, 3),
            fill(colors.buttonFill),
          );
        }
      case ComponentType.colorRow:
        final cs = [
          colors.keyRed,
          colors.keyGreen,
          colors.keyYellow,
          colors.keyBlue,
        ];
        const xs = [1.0, 7.8, 14.6, 21.4];
        for (var i = 0; i < 4; i++) {
          canvas.drawRRect(rr(xs[i], 11, 5.5, 6, 3), fill(cs[i]));
        }
    }
  }

  @override
  bool shouldRepaint(_PaletteIconPainter old) =>
      old.template != template || old.colors != colors;
}

/// Palette icon of a single button with a fixed label.
class _LabelledIcon extends StatelessWidget {
  const _LabelledIcon({required this.label});

  final Label label;

  @override
  Widget build(BuildContext context) {
    final colors = RemoteColors.of(context);
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.buttonFill,
        borderRadius: BorderRadius.circular(6),
      ),
      child: IconTheme(
        data: IconThemeData(color: colors.onButton, size: 16),
        child: DefaultTextStyle(
          style: TextStyle(color: colors.onButton, fontSize: 10),
          child: LabelGlyph(label: label),
        ),
      ),
    );
  }
}
