import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/l10n/l10n.dart';

enum StatusTone { done, info, error }

@immutable
class StatusMessage {
  const StatusMessage({
    required this.title,
    required this.text,
    this.tone = StatusTone.done,
  });

  /// A few words, shown in mono caps (e.g. "Import done").
  final String title;

  /// One or two sentences: what happened, then what to do if anything.
  final String text;
  final StatusTone tone;
}

/// Drives a [StatusNotice]. Done and info notices close by themselves after
/// [duration]; errors stay until dismissed or replaced.
class StatusNoticeController extends ChangeNotifier {
  StatusNoticeController({this.duration = const Duration(seconds: 5)});

  final Duration duration;

  StatusMessage? _message;
  int _serial = 0;
  Timer? _timer;

  StatusMessage? get message => _message;

  /// Changes with every [show], so the same message shown twice animates.
  int get serial => _serial;

  /// How long the current notice stays; null when it stays until dismissed.
  Duration? get lifetime =>
      _message == null || _message!.tone == StatusTone.error ? null : duration;

  void show(StatusMessage message) {
    _timer?.cancel();
    _message = message;
    _serial++;
    final lifetime = this.lifetime;
    _timer = lifetime == null ? null : Timer(lifetime, clear);
    notifyListeners();
  }

  void clear() {
    _timer?.cancel();
    _timer = null;
    if (_message == null) return;
    _message = null;
    _serial++;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// An outlined notice for the top of a screen, right under its header.
///
/// Takes no space while empty and pushes the content down when it shows,
/// so it never covers anything. A notice that closes by itself drains its
/// border as it runs out.
class StatusNotice extends StatelessWidget {
  const StatusNotice({super.key, required this.controller});

  final StatusNoticeController controller;

  static const _motion = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _motion;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final message = controller.message;
        return AnimatedSize(
          duration: duration,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, -0.1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: KeyedSubtree(
              key: ValueKey(controller.serial),
              child: message == null
                  ? const SizedBox(width: double.infinity)
                  : _NoticeBox(
                      message,
                      lifetime: controller.lifetime,
                      onDismiss: controller.clear,
                    ),
            ),
          ),
        );
      },
    );
  }
}

const double _borderWidth = 1.5;
const double _radius = 6;

const double _faintBorder = 0.25;

/// The draining stroke starts at full strength and ends at this.
const double _drainEndAlpha = 0.6;

class _NoticeBox extends StatelessWidget {
  const _NoticeBox(
    this.message, {
    required this.lifetime,
    required this.onDismiss,
  });

  final StatusMessage message;

  final Duration? lifetime;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (border, accent, icon) = switch (message.tone) {
      StatusTone.done => (cs.onSurface, cs.onSurface, Icons.check),
      StatusTone.info => (
        cs.outline,
        cs.onSurfaceVariant,
        Icons.remove_circle_outline,
      ),
      StatusTone.error => (cs.error, cs.error, Icons.error_outline),
    };
    final content = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 0, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.title.toUpperCase(),
                  style: MonoTextTheme.of(context).caps.copyWith(color: accent),
                ),
                const SizedBox(height: 4),
                Text(
                  message.text,
                  style: theme.textTheme.bodyMedium!.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          // Pulled up so the 44 px target lines up with the title row.
          Transform.translate(
            offset: const Offset(0, -10),
            child: IconButton(
              onPressed: onDismiss,
              tooltip: context.l10n.commonDismiss,
              icon: const Icon(Icons.close, size: 18),
              color: cs.onSurfaceVariant,
              style: IconButton.styleFrom(
                minimumSize: const Size.square(44),
                splashFactory: NoSplash.splashFactory,
              ),
            ),
          ),
        ],
      ),
    );

    final lifetime = this.lifetime;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: lifetime == null
            ? DecoratedBox(decoration: _outline(border), child: content)
            : DecoratedBox(
                decoration: _outline(
                  border.withValues(alpha: border.a * _faintBorder),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1, end: 0),
                  duration: lifetime,
                  builder: (context, t, child) => CustomPaint(
                    foregroundPainter: _DrainPainter(
                      remaining: t,
                      color: border.withValues(
                        alpha:
                            border.a *
                            (_drainEndAlpha + (1 - _drainEndAlpha) * t),
                      ),
                    ),
                    child: child,
                  ),
                  child: content,
                ),
              ),
      ),
    );
  }

  static BoxDecoration _outline(Color color) => BoxDecoration(
    border: Border.all(color: color, width: _borderWidth),
    borderRadius: BorderRadius.circular(_radius),
  );
}

/// A stroke laid exactly over the box's border, running clockwise from the
/// top-left corner, of which only the [remaining] fraction (1 → 0) is drawn.
class _DrainPainter extends CustomPainter {
  const _DrainPainter({required this.remaining, required this.color});

  final double remaining;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (remaining <= 0) return;
    // The border is painted inside the box, so its centre line sits half a
    // stroke in from the edge.
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(_borderWidth / 2),
      const Radius.circular(_radius - _borderWidth / 2),
    );
    final metric = (Path()..addRRect(rrect)).computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * remaining),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _borderWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_DrainPainter old) =>
      old.remaining != remaining || old.color != color;
}
