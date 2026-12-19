import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';

const _paletteTypes = [
  ComponentType.single,
  ComponentType.power,
  ComponentType.numberPad,
  ComponentType.dPad,
  ComponentType.rocker,
  ComponentType.colorRow,
];

String _paletteName(ComponentType t) => switch (t) {
  ComponentType.single => 'Button',
  ComponentType.power => 'Power',
  ComponentType.numberPad => 'Numbers',
  ComponentType.dPad => 'D-pad',
  ComponentType.rocker => 'Rocker',
  ComponentType.colorRow => 'Colours',
};

/// Horizontal strip of component types that can be added to the grid.
class ComponentPalette extends StatelessWidget {
  const ComponentPalette({super.key, this.onDragStarted});

  final VoidCallback? onDragStarted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _paletteTypes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = _paletteTypes[i];
          return Draggable<ComponentType>(
            data: t,
            affinity: Axis.vertical,
            onDragStarted: onDragStarted,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: FractionalTranslation(
              translation: const Offset(-0.5, -0.5),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                child: PaletteTile(type: t),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: 0.4,
              child: PaletteTile(type: t),
            ),
            child: PaletteTile(type: t),
          );
        },
      ),
    );
  }
}

class PaletteTile extends StatelessWidget {
  const PaletteTile({super.key, required this.type});

  final ComponentType type;

  @override
  Widget build(BuildContext context) {
    final name = _paletteName(type);
    return SizedBox(
      width: 76,
      height: 80,
      child: Semantics(
        label: name,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: const Size(28, 28),
              painter: _PaletteIconPainter(type, RemoteColors.of(context)),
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
  _PaletteIconPainter(this.type, this.colors);

  final ComponentType type;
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

    switch (type) {
      case ComponentType.single:
        canvas.drawRRect(rr(4, 7, 20, 14, 4), fill(colors.buttonFill));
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
      old.type != type || old.colors != colors;
}
