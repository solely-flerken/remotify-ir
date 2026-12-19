import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_layout.dart';

const Size _maxOutline = Size(60, 120);
const Size _emptyOutline = Size(36, 76);

/// Small outline of a remote's body and buttons, for list tiles.
class RemoteOutline extends StatelessWidget {
  const RemoteOutline({super.key, required this.remote});

  final Remote remote;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final components = remote.components;
    if (components.isEmpty) {
      return SizedBox.fromSize(
        size: _emptyOutline,
        child: CustomPaint(
          painter: _OutlinePainter(
            remote: remote,
            designSize: Size.zero,
            minY: 0,
            line: cs.onInverseSurface,
            accent: cs.tertiary,
            ghost: cs.onSurfaceVariant,
          ),
        ),
      );
    }
    final minY = components.map((c) => c.y).reduce(math.min);
    final maxY = components.map((c) => c.y + c.h).reduce(math.max);
    const pad = GridMath.cellPitch * 0.5;
    final design = Size(
      GridMath.spanToPx(gridColumns) + 2 * pad,
      GridMath.spanToPx(maxY - minY) + 2 * pad,
    );
    final scale = math.min(
      _maxOutline.width / design.width,
      _maxOutline.height / design.height,
    );
    return SizedBox(
      width: design.width * scale,
      height: design.height * scale,
      child: CustomPaint(
        painter: _OutlinePainter(
          remote: remote,
          designSize: design,
          minY: minY,
          line: cs.onInverseSurface,
          accent: cs.tertiary,
          ghost: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _OutlinePainter extends CustomPainter {
  _OutlinePainter({
    required this.remote,
    required this.designSize,
    required this.minY,
    required this.line,
    required this.accent,
    required this.ghost,
  });

  final Remote remote;
  final Size designSize;
  final int minY;
  final Color line;
  final Color accent;
  final Color ghost;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.5;
    final body = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(stroke / 2),
      Radius.circular(size.width * 0.15),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (remote.components.isEmpty) return;

    final scale = size.width / designSize.width;
    canvas.save();
    canvas.scale(scale);
    canvas.translate(GridMath.cellPitch * 0.5, GridMath.cellPitch * 0.5);
    for (final c in remote.components) {
      final rect = GridMath.cellRect(c.x, c.y - minY, c.w, c.h);
      final layouts = layoutComponent(c, rect.size);
      for (var i = 0; i < layouts.length; i++) {
        final l = layouts[i];
        final color = l.face == ButtonFace.ghost
            ? ghost
            : (c.buttons[i].label == Label.power ? accent : line);
        canvas.drawPath(
          l.shape.getOuterPath(l.rect.shift(rect.topLeft)),
          Paint()..color = color,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.remote != remote ||
      old.line != line ||
      old.accent != accent ||
      old.ghost != ghost;
}
