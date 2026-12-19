import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/shared/widgets/dashed_rrect_painter.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_view.dart';
import 'package:remotify_ir/shared/widgets/remote_view/dot_grid.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_button_view.dart';

enum RemoteViewMode { use, edit }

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
      );
    }
    final components = remote.components;
    if (components.isEmpty) return const SizedBox.shrink();
    final minY = components.map((c) => c.y).reduce(math.min);
    final maxY = components.map((c) => c.y + c.h).reduce(math.max);
    final rows = maxY - minY;
    final dw = GridMath.spanToPx(gridColumns);
    final dh = GridMath.spanToPx(rows);

    return LayoutBuilder(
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
                        buttonStateOf: buttonStateOf,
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
  });

  final Remote remote;
  final double maxScale;
  final void Function(ComponentType, Offset gridPx)? onDragOver;
  final void Function(ComponentType, Offset gridPx)? onDrop;
  final VoidCallback? onDragExit;
  final CellBox? highlight;
  final bool highlightValid;

  @override
  State<_EditCanvas> createState() => _EditCanvasState();
}

class _EditCanvasState extends State<_EditCanvas> {
  final GlobalKey _box = GlobalKey();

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
                    for (final c in components)
                      Positioned.fromRect(
                        rect: GridMath.cellRect(
                          c.x - b.left,
                          c.y - b.top,
                          c.w,
                          c.h,
                        ),
                        child: ComponentView(key: ValueKey(c.id), component: c),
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
