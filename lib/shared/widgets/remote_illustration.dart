import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_palette.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/l10n/l10n.dart';

enum RemoteIllustrationVariant { cameraFrame, photo, scanning }

/// Dark panel with a painted remote: the camera frame hint, the photo
/// stand-in, or the photo with the button groups found so far outlined.
class RemoteIllustration extends StatelessWidget {
  const RemoteIllustration({required this.variant, super.key});

  final RemoteIllustrationVariant variant;

  static const double height = 380;

  String _label(AppLocalizations l10n) => switch (variant) {
    RemoteIllustrationVariant.cameraFrame => l10n.illustrationFrame,
    RemoteIllustrationVariant.photo => l10n.illustrationPhoto,
    RemoteIllustrationVariant.scanning => l10n.illustrationScanning,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = RemoteColors.of(context);
    final isFrame = variant == RemoteIllustrationVariant.cameraFrame;
    return Semantics(
      label: _label(context.l10n),
      image: true,
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: colors.illustrationBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: CustomPaint(
          size: isFrame ? const Size(200, 320) : const Size(156, 359),
          painter: _RemotePainter(
            variant: variant,
            white: AppPalette.white,
            found: cs.error,
          ),
        ),
      ),
    );
  }
}

class _RemotePainter extends CustomPainter {
  _RemotePainter({
    required this.variant,
    required this.white,
    required this.found,
  });

  final RemoteIllustrationVariant variant;
  final Color white;
  final Color found;

  static const _padPoints = [
    Offset(82, 96),
    Offset(100, 96),
    Offset(118, 96),
    Offset(82, 110),
    Offset(100, 110),
    Offset(118, 110),
    Offset(82, 124),
    Offset(100, 124),
    Offset(118, 124),
  ];
  static const _bodyRect = Rect.fromLTWH(62, 34, 76, 252);
  static final _body = RRect.fromRectAndRadius(
    _bodyRect,
    const Radius.circular(32),
  );

  Paint _stroke(Color c, double w, {bool round = false}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = c
    ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
    ..strokeJoin = round ? StrokeJoin.round : StrokeJoin.miter;

  Iterable<RRect> get _keyRects => [78.0, 91.0, 104.0, 117.0].map(
    (x) => RRect.fromRectAndRadius(
      Rect.fromLTWH(x, 232, 9, 4),
      const Radius.circular(2),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (variant == RemoteIllustrationVariant.cameraFrame) {
      _paintFrame(canvas);
    } else {
      canvas.scale(size.width / 120);
      canvas.translate(-40, -22);
      _paintPhoto(canvas);
    }
    canvas.restore();
  }

  void _paintFrame(Canvas canvas) {
    final bracket = _stroke(white, 2.5, round: true);
    final corners = Path()
      ..moveTo(14, 46)
      ..relativeLineTo(0, -28)
      ..relativeLineTo(28, 0)
      ..moveTo(158, 18)
      ..relativeLineTo(28, 0)
      ..relativeLineTo(0, 28)
      ..moveTo(186, 274)
      ..relativeLineTo(0, 28)
      ..relativeLineTo(-28, 0)
      ..moveTo(42, 302)
      ..relativeLineTo(-28, 0)
      ..relativeLineTo(0, -28);
    canvas.drawPath(corners, bracket);

    final dim = white.withValues(alpha: 0.45);
    final line = _stroke(dim, 1.5);
    final fill = Paint()..color = dim;
    canvas.drawRRect(_body, line);
    canvas.drawCircle(const Offset(82, 62), 6, line);
    canvas.drawCircle(const Offset(100, 170), 24, line);
    canvas.drawCircle(const Offset(100, 170), 8, line);
    for (final p in _padPoints) {
      canvas.drawCircle(p, 3, fill);
    }
    for (final r in _keyRects) {
      canvas.drawRRect(r, fill);
    }
  }

  void _paintPhoto(Canvas canvas) {
    canvas.drawRRect(_body, _stroke(white, 1.5));
    final line = _stroke(white, 1.2);
    canvas.drawCircle(const Offset(82, 62), 6, line);
    for (final p in _padPoints) {
      canvas.drawCircle(p, 3.5, line);
    }
    canvas.drawCircle(const Offset(100, 170), 24, line);
    canvas.drawCircle(const Offset(100, 170), 8, line);
    for (final r in _keyRects) {
      canvas.drawRRect(r, line);
    }

    if (variant == RemoteIllustrationVariant.scanning) {
      final dash = _stroke(found, 2);
      const groups = [
        (Rect.fromLTWH(72, 52, 20, 20), 4.0),
        (Rect.fromLTWH(70, 86, 60, 48), 6.0),
        (Rect.fromLTWH(72, 142, 56, 56), 6.0),
      ];
      for (final (rect, radius) in groups) {
        _drawDashed(
          canvas,
          Path()
            ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius))),
          dash,
          on: 4,
          off: 3,
        );
      }
    }
  }

  void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double on,
    required double off,
  }) {
    for (final ui.PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + on), paint);
        d += on + off;
      }
    }
  }

  @override
  bool shouldRepaint(_RemotePainter old) =>
      old.variant != variant || old.white != white || old.found != found;
}
