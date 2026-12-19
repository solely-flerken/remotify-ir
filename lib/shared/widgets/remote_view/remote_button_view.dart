import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/shared/widgets/label_glyph.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_layout.dart';

/// Visual state of a button. Capture states come later.
enum ButtonVisualState { normal }

class RemoteButtonView extends StatefulWidget {
  const RemoteButtonView({
    super.key,
    required this.button,
    required this.layout,
    this.state = ButtonVisualState.normal,
    this.onTap,
    this.onPressStart,
    this.onPressEnd,
  });

  final RemoteButton button;
  final ButtonLayout layout;
  final ButtonVisualState state;
  final VoidCallback? onTap;
  final VoidCallback? onPressStart;
  final VoidCallback? onPressEnd;

  @override
  State<RemoteButtonView> createState() => _RemoteButtonViewState();
}

class _RemoteButtonViewState extends State<RemoteButtonView> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  void dispose() {
    if (_pressed) widget.onPressEnd?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = RemoteColors.of(context);
    final layout = widget.layout;
    final label = widget.button.label;
    final fill = layout.face == ButtonFace.ghost
        ? Colors.transparent
        : switch (label) {
            Label.power => colors.powerFill,
            Label.ok => colors.okFill,
            _ => colors.buttonFill,
          };
    final visual = layout.rect.shift(-layout.hitRect.topLeft);

    return Positioned.fromRect(
      rect: layout.hitRect,
      child: Semantics(
        button: true,
        enabled: widget.onTap != null || widget.onPressStart != null,
        label: LabelGlyph.semanticLabel(label),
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
            _setPressed(true);
            widget.onPressStart?.call();
          },
          onTapUp: (_) {
            _setPressed(false);
            widget.onPressEnd?.call();
          },
          onTapCancel: () {
            _setPressed(false);
            widget.onPressEnd?.call();
          },
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _pressed ? 0.96 : 1,
            duration: const Duration(milliseconds: 100),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fromRect(
                  rect: visual,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: fill,
                      shape: layout.shape,
                    ),
                    child: Center(
                      child: IconTheme(
                        data: IconThemeData(color: colors.onButton),
                        child: DefaultTextStyle(
                          style: TextStyle(color: colors.onButton),
                          child: LabelGlyph(label: label),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
