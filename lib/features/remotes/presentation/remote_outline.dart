import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_layout.dart';

const Size _maxOutline = Size(60, 120);
const Size _emptyOutline = Size(36, 76);

/// Screen-px gap between the body outline and the buttons, independent of
/// how far the remote is scaled down.
const double _pad = 6;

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
            minX: 0,
            minY: 0,
            line: cs.onInverseSurface,
            accent: cs.tertiary,
            ghost: cs.onSurfaceVariant,
          ),
        ),
      );
    }
    final minX = components.map((c) => c.x).reduce(math.min);
    final maxX = components.map((c) => c.x + c.w).reduce(math.max);
    final minY = components.map((c) => c.y).reduce(math.min);
    final maxY = components.map((c) => c.y + c.h).reduce(math.max);
    final design = Size(
      GridMath.spanToPx(maxX - minX),
      GridMath.spanToPx(maxY - minY),
    );
    final scale = math.min(
      (_maxOutline.width - 2 * _pad) / design.width,
      (_maxOutline.height - 2 * _pad) / design.height,
    );
    return SizedBox(
      width: design.width * scale + 2 * _pad,
      height: design.height * scale + 2 * _pad,
      child: CustomPaint(
        painter: _OutlinePainter(
          remote: remote,
          designSize: design,
          minX: minX,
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
    required this.minX,
    required this.minY,
    required this.line,
    required this.accent,
    required this.ghost,
  });

  final Remote remote;
  final Size designSize;
  final int minX;
  final int minY;
  final Color line;
  final Color accent;
  final Color ghost;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.5;
    final body = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(stroke / 2),
      // Capped so the corners never cut into the padding on wide remotes.
      Radius.circular(math.min(size.shortestSide * 0.15, 9)),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (remote.components.isEmpty) return;

    final scale = (size.width - 2 * _pad) / designSize.width;
    canvas.save();
    canvas.translate(_pad, _pad);
    canvas.scale(scale);
    for (final c in remote.components) {
      final rect = GridMath.cellRect(c.x - minX, c.y - minY, c.w, c.h);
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
