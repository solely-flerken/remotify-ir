import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/dashed_rrect_painter.dart';
import 'package:remotify_ir/shared/widgets/label_glyph.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_layout.dart';

/// Visual state of a button. [conflict] marks the button whose pattern a wrong press matched.
enum ButtonVisualState { normal, waiting, current, captured, skipped, conflict }

class RemoteButtonView extends StatefulWidget {
  const RemoteButtonView({
    super.key,
    required this.button,
    required this.layout,
    this.state = ButtonVisualState.normal,
    this.onRing = false,
    this.onTap,
    this.onPressStart,
    this.onPressEnd,
  });

  final RemoteButton button;
  final ButtonLayout layout;
  final ButtonVisualState state;

  /// Sits on a dark ring (d-pad, rocker), which changes capture styling.
  final bool onRing;
  final VoidCallback? onTap;
  final VoidCallback? onPressStart;
  final VoidCallback? onPressEnd;

  @override
  State<RemoteButtonView> createState() => _RemoteButtonViewState();
}

class _RemoteButtonViewState extends State<RemoteButtonView> {
  /// Shortest time the pressed look stays on screen. A quick tap can deliver
  /// tap down and tap up together (the zoom viewer delays tap down until it
  /// rules out a pan), which would otherwise never paint the pressed state.
  static const _minPressedVisible = Duration(milliseconds: 150);

  bool _pressed = false;
  final Stopwatch _pressedFor = Stopwatch();
  Timer? _releaseTimer;

  void _press() {
    _releaseTimer?.cancel();
    _pressedFor
      ..reset()
      ..start();
    if (!_pressed) setState(() => _pressed = true);
  }

  void _release() {
    final remaining = _minPressedVisible - _pressedFor.elapsed;
    _releaseTimer?.cancel();
    if (remaining > Duration.zero) {
      _releaseTimer = Timer(remaining, _unpress);
    } else {
      _unpress();
    }
  }

  void _unpress() {
    if (mounted && _pressed) setState(() => _pressed = false);
  }

  @override
  void dispose() {
    _releaseTimer?.cancel();
    if (_pressed) widget.onPressEnd?.call();
    super.dispose();
  }

  _ButtonLook _resolve(RemoteColors colors) {
    final layout = widget.layout;
    final label = widget.button.label;
    final ghost = layout.face == ButtonFace.ghost;
    final tint = ghost ? null : widget.button.color;
    final normalFill = ghost
        ? Colors.transparent
        : tint != null
        ? colors.buttonColorFill(tint)
        : switch (label) {
            Label.power => colors.powerFill,
            Label.ok => colors.okFill,
            _ => colors.buttonFill,
          };
    switch (widget.state) {
      case ButtonVisualState.normal:
      case ButtonVisualState.captured:
        return _ButtonLook(
          // Pressed: a light wash over the fill (lightens the ring under ghosts).
          fill: _pressed
              ? Color.alphaBlend(colors.pressOverlay, normalFill)
              : normalFill,
          shape: layout.shape,
          glyph: tint != null ? colors.onButtonColor(tint) : colors.onButton,
        );
      case ButtonVisualState.current:
        return _ButtonLook(
          fill: colors.currentFill,
          shape: layout.shape,
          glyph: colors.onCurrent,
          halo: [
            BoxShadow(color: colors.currentFill, spreadRadius: 3.5),
            BoxShadow(color: colors.captureHaloGap, spreadRadius: 2),
          ],
        );
      case ButtonVisualState.waiting:
        final shape = layout.shape;
        return _ButtonLook(
          fill: colors.waitingFill,
          shape: widget.onRing || shape is! OutlinedBorder
              ? shape
              : shape.copyWith(
                  side: BorderSide(
                    width: 1.5,
                    color: colors.waitingOutline,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
                ),
          glyph: colors.onWaiting,
        );
      case ButtonVisualState.skipped:
        return widget.onRing
            ? _ButtonLook(
                fill: Colors.transparent,
                shape: layout.shape,
                glyph: colors.skippedOutlineOnRing,
                dashColor: colors.skippedOutlineOnRing,
              )
            : _ButtonLook(
                fill: colors.waitingFill,
                shape: layout.shape,
                glyph: colors.onWaiting,
                dashColor: colors.waitingOutline,
              );
      case ButtonVisualState.conflict:
        final shape = layout.shape;
        return _ButtonLook(
          fill: normalFill,
          shape: shape is! OutlinedBorder
              ? shape
              : shape.copyWith(
                  side: BorderSide(
                    width: 2,
                    color: colors.conflictOutline,
                    strokeAlign: widget.onRing
                        ? BorderSide.strokeAlignInside
                        : BorderSide.strokeAlignOutside,
                  ),
                ),
          glyph: colors.onButton,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = RemoteColors.of(context);
    final layout = widget.layout;
    final label = widget.button.label;
    final text = label == Label.none ? widget.button.text : null;
    final look = _resolve(colors);
    final visual = layout.rect.shift(-layout.hitRect.topLeft);

    final button = Semantics(
      button: true,
      enabled: widget.onTap != null || widget.onPressStart != null,
      label: text ?? LabelGlyph.localizedLabel(context.l10n, label),
      onTap:
          widget.onTap ??
          (widget.onPressStart != null
              ? () {
                  widget.onPressStart!();
                  widget.onPressEnd?.call();
                }
              : null),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          _press();
          widget.onPressStart?.call();
        },
        onTapUp: (_) {
          _release();
          widget.onPressEnd?.call();
        },
        onTapCancel: () {
          _release();
          widget.onPressEnd?.call();
        },
        onTap: widget.onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: visual,
              // Scales the drawn button only, so it shrinks in place even
              // when its hit area is larger and off-centre.
              child: AnimatedScale(
                scale: _pressed ? 0.92 : 1,
                duration: const Duration(milliseconds: 100),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: look.fill,
                    shape: look.shape,
                    shadows: look.halo,
                  ),
                  child: CustomPaint(
                    foregroundPainter: look.dashColor == null
                        ? null
                        : DashedShapePainter(
                            shape: layout.shape,
                            color: look.dashColor!,
                          ),
                    child: Center(
                      child: IconTheme(
                        data: IconThemeData(color: look.glyph),
                        child: DefaultTextStyle(
                          style: TextStyle(color: look.glyph),
                          child: text == null
                              ? LabelGlyph(label: label)
                              : Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: LabelGlyph.text(text),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final hitPath = layout.hitPath;
    return Positioned.fromRect(
      rect: layout.hitRect,
      child: hitPath == null ? button : _HitPath(path: hitPath, child: button),
    );
  }
}

/// Takes taps only inside [path], letting the rest fall through to whatever
/// lies below (such as a neighbouring button whose hit area overlaps).
class _HitPath extends SingleChildRenderObjectWidget {
  const _HitPath({required this.path, super.child});

  final Path path;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHitPath(path);

  @override
  void updateRenderObject(BuildContext context, _RenderHitPath renderObject) =>
      renderObject.path = path;
}

class _RenderHitPath extends RenderProxyBox {
  _RenderHitPath(this.path);

  Path path;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      path.contains(position) && super.hitTest(result, position: position);
}

class _ButtonLook {
  const _ButtonLook({
    required this.fill,
    required this.shape,
    required this.glyph,
    this.dashColor,
    this.halo,
  });

  final Color fill;
  final ShapeBorder shape;
  final Color glyph;
  final Color? dashColor;
  final List<BoxShadow>? halo;
}
