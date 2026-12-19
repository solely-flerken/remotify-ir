import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/shared/widgets/dashed_rrect_painter.dart';
import 'package:remotify_ir/shared/widgets/delete_badge.dart';
import 'package:remotify_ir/shared/widgets/jiggle.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_view.dart';
import 'package:remotify_ir/shared/widgets/remote_view/dot_grid.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_button_view.dart';

enum RemoteViewMode {
  use,

  /// Every Button unmapped: all Buttons in the waiting style, not interactive.
  unmapped,

  /// Interactive only through [RemoteView.onButtonTap].
  capture,

  /// Capture with a wrong-press warning showing: same as capture.
  warning,
  edit,
}

/// Renders a [Remote] scaled uniformly to fit the available space.
class RemoteView extends StatelessWidget {
  const RemoteView({
    super.key,
    required this.remote,
    this.mode = RemoteViewMode.use,
    this.buttonStateOf,
    this.onButtonTap,
    this.onButtonPressStart,
    this.onButtonPressEnd,
    this.maxScale = 1,
    this.onDragOver,
    this.onDrop,
    this.onDragExit,
    this.highlight,
    this.highlightValid = true,
    this.deleting = false,
    this.onComponentLongPress,
    this.onComponentDelete,
  });

  final Remote remote;
  final RemoteViewMode mode;
  final ButtonVisualState Function(RemoteButton)? buttonStateOf;
  final ValueChanged<RemoteButton>? onButtonTap;
  final ValueChanged<RemoteButton>? onButtonPressStart;
  final ValueChanged<RemoteButton>? onButtonPressEnd;
  final double maxScale;

  /// Edit mode only: a [ComponentType] is dragged over the grid at [Offset]
  /// (grid px relative to the grid origin cell).
  final void Function(ComponentType, Offset gridPx)? onDragOver;
  final void Function(ComponentType, Offset gridPx)? onDrop;
  final VoidCallback? onDragExit;

  /// Edit mode only: drop preview footprint in cells.
  final CellBox? highlight;
  final bool highlightValid;

  /// Edit mode only: delete mode (jiggle + badges).
  final bool deleting;
  final ValueChanged<Component>? onComponentLongPress;
  final ValueChanged<Component>? onComponentDelete;

  @override
  Widget build(BuildContext context) {
    if (mode == RemoteViewMode.edit) {
      return _EditCanvas(
        remote: remote,
        maxScale: maxScale,
        onDragOver: onDragOver,
        onDrop: onDrop,
        onDragExit: onDragExit,
        highlight: highlight,
        highlightValid: highlightValid,
        deleting: deleting,
        onComponentLongPress: onComponentLongPress,
        onComponentDelete: onComponentDelete,
      );
    }
    final components = remote.components;
    if (components.isEmpty) return const SizedBox.shrink();
    final minY = components.map((c) => c.y).reduce(math.min);
    final maxY = components.map((c) => c.y + c.h).reduce(math.max);
    final rows = maxY - minY;
    final dw = GridMath.spanToPx(gridColumns);
    final dh = GridMath.spanToPx(rows);

    final stateOf =
        buttonStateOf ??
        (mode == RemoteViewMode.unmapped
            ? (RemoteButton _) => ButtonVisualState.waiting
            : null);

    final view = LayoutBuilder(
      builder: (context, constraints) {
        var s = math.min(maxScale, constraints.maxWidth / dw);
        if (constraints.hasBoundedHeight) {
          s = math.min(s, constraints.maxHeight / dh);
        }
        return SizedBox(
          width: dw * s,
          height: dh * s,
          child: FittedBox(
            child: SizedBox(
              width: dw,
              height: dh,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final c in components)
                    Positioned.fromRect(
                      rect: GridMath.cellRect(c.x, c.y - minY, c.w, c.h),
                      child: ComponentView(
                        key: ValueKey(c.id),
                        component: c,
                        buttonStateOf: stateOf,
                        onButtonTap: onButtonTap,
                        onButtonPressStart: onButtonPressStart,
                        onButtonPressEnd: onButtonPressEnd,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    final blocked =
        mode == RemoteViewMode.unmapped ||
        ((mode == RemoteViewMode.capture || mode == RemoteViewMode.warning) &&
            onButtonTap == null);
    return blocked ? IgnorePointer(child: view) : view;
  }
}

class _EditCanvas extends StatefulWidget {
  const _EditCanvas({
    required this.remote,
    required this.maxScale,
    this.onDragOver,
    this.onDrop,
    this.onDragExit,
    this.highlight,
    this.highlightValid = true,
    this.deleting = false,
    this.onComponentLongPress,
    this.onComponentDelete,
  });

  final Remote remote;
  final double maxScale;
  final void Function(ComponentType, Offset gridPx)? onDragOver;
  final void Function(ComponentType, Offset gridPx)? onDrop;
  final VoidCallback? onDragExit;
  final CellBox? highlight;
  final bool highlightValid;
  final bool deleting;
  final ValueChanged<Component>? onComponentLongPress;
  final ValueChanged<Component>? onComponentDelete;

  @override
  State<_EditCanvas> createState() => _EditCanvasState();
}

class _EditCanvasState extends State<_EditCanvas> {
  static const _overhang = 12.0;

  final GlobalKey _box = GlobalKey();

  Rect _rectOf(Component c, CellBounds b) =>
      GridMath.cellRect(c.x - b.left, c.y - b.top, c.w, c.h);

  @override
  Widget build(BuildContext context) {
    final components = widget.remote.components;
    final colors = RemoteColors.of(context);
    final b = GridMath.gridBounds(
      components.map((c) => (x: c.x, y: c.y, w: c.w, h: c.h)),
      columns: gridColumns,
    );
    final columns = b.right - b.left;
    final rows = b.bottom - b.top;
    final dw = GridMath.spanToPx(columns);
    final dh = GridMath.spanToPx(rows);
    final h = widget.highlight;

    Offset toGrid(Offset global) {
      final box = _box.currentContext?.findRenderObject() as RenderBox?;
      final local = box?.globalToLocal(global) ?? Offset.zero;
      return local +
          Offset(GridMath.cellToPx(b.left), GridMath.cellToPx(b.top));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        var s = math.min(widget.maxScale, constraints.maxWidth / dw);
        if (constraints.hasBoundedHeight) {
          s = math.min(s, constraints.maxHeight / dh);
        }
        return SizedBox(
          width: dw * s,
          height: dh * s,
          child: FittedBox(
            child: DragTarget<ComponentType>(
              onWillAcceptWithDetails: (_) => true,
              onMove: (d) => widget.onDragOver?.call(d.data, toGrid(d.offset)),
              onLeave: (_) => widget.onDragExit?.call(),
              onAcceptWithDetails: (d) =>
                  widget.onDrop?.call(d.data, toGrid(d.offset)),
              builder: (context, _, _) => SizedBox(
                key: _box,
                width: dw,
                height: dh,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: DotGridPainter(
                          columns: columns,
                          rows: rows,
                          color: colors.gridDot,
                        ),
                      ),
                    ),
                    // Two passes: badges live in a second pass so they paint
                    // above neighbouring components (z-order). Each badge
                    // layer is inflated by _overhang and shares the jiggle
                    // pivot (same centre) with its component. The canvas has
                    // a one-cell margin, so overhanging badges stay inside
                    // the canvas and remain hit-testable.
                    for (var i = 0; i < components.length; i++)
                      Positioned.fromRect(
                        rect: _rectOf(components[i], b),
                        child: Jiggle(
                          key: ValueKey(components[i].id),
                          enabled: widget.deleting,
                          degrees: 1.5,
                          halfPhase: i.isOdd,
                          child: widget.deleting
                              ? IgnorePointer(
                                  child: ComponentView(
                                    component: components[i],
                                  ),
                                )
                              : GestureDetector(
                                  onLongPress:
                                      widget.onComponentLongPress == null
                                      ? null
                                      : () => widget.onComponentLongPress!(
                                          components[i],
                                        ),
                                  child: ComponentView(
                                    component: components[i],
                                  ),
                                ),
                        ),
                      ),
                    if (widget.deleting)
                      for (var i = 0; i < components.length; i++)
                        Positioned.fromRect(
                          rect: _rectOf(components[i], b).inflate(_overhang),
                          child: Jiggle(
                            key: ValueKey('del-${components[i].id}'),
                            enabled: true,
                            degrees: 1.5,
                            halfPhase: i.isOdd,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: DeleteBadge(
                                    semanticLabel:
                                        'Delete ${ComponentView.semanticName(components[i])}',
                                    onPressed: () => widget.onComponentDelete
                                        ?.call(components[i]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    if (h != null)
                      Positioned.fromRect(
                        rect: GridMath.cellRect(
                          h.x - b.left,
                          h.y - b.top,
                          h.w,
                          h.h,
                        ),
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: DashedRRectPainter(
                              color: widget.highlightValid
                                  ? colors.dropOutline
                                  : colors.dropOutlineInvalid,
                              radius: 12,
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
      },
    );
  }
}
