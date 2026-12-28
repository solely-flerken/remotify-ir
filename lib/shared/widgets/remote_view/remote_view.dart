import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_template.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/blank_tap_region.dart';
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
    this.onMoveOver,
    this.onMoveDrop,
    this.onDragExit,
    this.highlight,
    this.highlightValid = true,
    this.deleting = false,
    this.onComponentLongPress,
    this.onComponentDelete,
    this.onButtonEdit,
  });

  final Remote remote;
  final RemoteViewMode mode;
  final ButtonVisualState Function(RemoteButton)? buttonStateOf;
  final ValueChanged<RemoteButton>? onButtonTap;
  final ValueChanged<RemoteButton>? onButtonPressStart;
  final ValueChanged<RemoteButton>? onButtonPressEnd;
  final double maxScale;

  /// Edit mode only: a [ComponentTemplate] is dragged over the grid at [Offset]
  /// (grid px relative to the grid origin cell).
  final void Function(ComponentTemplate, Offset gridPx)? onDragOver;
  final void Function(ComponentTemplate, Offset gridPx)? onDrop;

  /// Edit mode only: a placed [Component] is dragged; `originPx` is its
  /// footprint's top-left in grid px.
  final void Function(Component, Offset originPx)? onMoveOver;
  final void Function(Component, Offset originPx)? onMoveDrop;
  final VoidCallback? onDragExit;

  /// Edit mode only: drop preview footprint in cells.
  final CellBox? highlight;
  final bool highlightValid;

  /// Edit mode only: delete mode (jiggle + badges).
  final bool deleting;
  final ValueChanged<Component>? onComponentLongPress;
  final ValueChanged<Component>? onComponentDelete;

  /// Edit mode only: a button of a placed [Component] is tapped. Not called
  /// while [deleting].
  final void Function(Component, RemoteButton)? onButtonEdit;

  @override
  Widget build(BuildContext context) {
    if (mode == RemoteViewMode.edit) {
      return _EditCanvas(
        remote: remote,
        maxScale: maxScale,
        onDragOver: onDragOver,
        onDrop: onDrop,
        onMoveOver: onMoveOver,
        onMoveDrop: onMoveDrop,
        onDragExit: onDragExit,
        highlight: highlight,
        highlightValid: highlightValid,
        deleting: deleting,
        onComponentLongPress: onComponentLongPress,
        onComponentDelete: onComponentDelete,
        onButtonEdit: onButtonEdit,
      );
    }
    final components = remote.components;
    final e = GridMath.extent(
      components.map((c) => (x: c.x, y: c.y, w: c.w, h: c.h)),
    );
    if (e == null) return const SizedBox.shrink();
    // A margin around the buttons so outer effects (the capture halo, the
    // pressed scale) aren't clipped at the edges of the zoomable view.
    const margin = 6.0;
    final dw = GridMath.spanToPx(e.right - e.left) + 2 * margin;
    final dh = GridMath.spanToPx(e.bottom - e.top) + 2 * margin;

    final stateOf =
        buttonStateOf ??
        (mode == RemoteViewMode.unmapped
            ? (RemoteButton _) => ButtonVisualState.waiting
            : null);

    final stack = SizedBox(
      width: dw,
      height: dh,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final c in components)
            Positioned.fromRect(
              rect: GridMath.cellRect(
                c.x - e.left,
                c.y - e.top,
                c.w,
                c.h,
              ).shift(const Offset(margin, margin)),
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
    );

    final view = LayoutBuilder(
      builder: (context, constraints) {
        var fit = constraints.maxWidth / dw;
        if (constraints.hasBoundedHeight) {
          fit = math.min(fit, constraints.maxHeight / dh);
        }
        if (fit >= maxScale) {
          return SizedBox(
            width: dw * maxScale,
            height: dh * maxScale,
            child: FittedBox(child: stack),
          );
        }
        final viewport = Size(
          constraints.maxWidth,
          constraints.hasBoundedHeight ? constraints.maxHeight : dh * fit,
        );
        return _ZoomableRemote(
          key: ValueKey((dw, dh, viewport)),
          viewport: viewport,
          fit: fit,
          maxScale: maxScale,
          child: stack,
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

/// A remote too big to fit [viewport] at a usable scale: pan and pinch-zoom
/// between [fit] and [maxScale], starting fitted and centred.
///
/// The remote is laid out fitted and centred to fill the viewport, and the
/// viewer only zooms from 1 up to `maxScale / fit`. The content then always
/// matches the viewport exactly at rest, which is the setup the viewer's
/// boundary clamping handles reliably (no initial translation to fight).
class _ZoomableRemote extends StatelessWidget {
  const _ZoomableRemote({
    super.key,
    required this.viewport,
    required this.fit,
    required this.maxScale,
    required this.child,
  });

  final Size viewport;
  final double fit;
  final double maxScale;

  /// The remote at design size.
  final SizedBox child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: viewport,
      child: InteractiveViewer(
        minScale: 1,
        maxScale: maxScale / fit,
        clipBehavior: Clip.hardEdge,
        child: Center(
          child: SizedBox(
            width: child.width! * fit,
            height: child.height! * fit,
            child: FittedBox(child: child),
          ),
        ),
      ),
    );
  }
}

class _EditCanvas extends StatefulWidget {
  const _EditCanvas({
    required this.remote,
    required this.maxScale,
    this.onDragOver,
    this.onDrop,
    this.onMoveOver,
    this.onMoveDrop,
    this.onDragExit,
    this.highlight,
    this.highlightValid = true,
    this.deleting = false,
    this.onComponentLongPress,
    this.onComponentDelete,
    this.onButtonEdit,
  });

  final Remote remote;

  /// Default zoom of the initial view.
  final double maxScale;
  final void Function(ComponentTemplate, Offset gridPx)? onDragOver;
  final void Function(ComponentTemplate, Offset gridPx)? onDrop;
  final void Function(Component, Offset originPx)? onMoveOver;
  final void Function(Component, Offset originPx)? onMoveDrop;
  final VoidCallback? onDragExit;
  final CellBox? highlight;
  final bool highlightValid;
  final bool deleting;
  final ValueChanged<Component>? onComponentLongPress;
  final ValueChanged<Component>? onComponentDelete;
  final void Function(Component, RemoteButton)? onButtonEdit;

  @override
  State<_EditCanvas> createState() => _EditCanvasState();
}

class _EditCanvasState extends State<_EditCanvas>
    with SingleTickerProviderStateMixin {
  static const _overhang = 12.0;
  static const _panBand = 48.0;

  /// Max auto-pan speed in logical px per second (at the very edge).
  static const _panSpeed = 840.0;
  static const _minView = 6;
  static const _viewerMaxScale = 1.5;

  final GlobalKey _box = GlobalKey();
  final GlobalKey _viewer = GlobalKey();
  final TransformationController _ctrl = TransformationController();
  bool _initialised = false;

  late final _panTicker = createTicker(_panStep);

  /// The drag currently over the canvas: its data, the last [DragTargetDetails]
  /// offset (global) and, for a placed [Component], the grab anchor.
  Object? _dragData;
  Offset _dragOffset = Offset.zero;
  Offset _moveAnchor = Offset.zero;

  /// True once the pointer has been inside the viewport, clear of the edge
  /// band, during this drag. Keeps palette drags (entering from the edge) from
  /// panning at once.
  bool _panArmed = false;

  /// Ticker time of the previous pan frame, for frame-rate independent speed.
  Duration _lastPanTick = Duration.zero;

  @override
  void dispose() {
    _panTicker.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  /// Pointer position (global) of the current drag.
  Offset get _pointer =>
      _dragData is Component ? _dragOffset + _moveAnchor : _dragOffset;

  /// Pan direction per axis in -1..1 for [p] (viewport-local), scaled by depth
  /// into the edge band; zero outside it.
  Offset _panDepth(Offset p, Size size) {
    double axis(double v, double extent) {
      if (v < _panBand) return -((_panBand - v) / _panBand).clamp(0.0, 1.0);
      if (v > extent - _panBand) {
        return ((v - (extent - _panBand)) / _panBand).clamp(0.0, 1.0);
      }
      return 0;
    }

    return Offset(axis(p.dx, size.width), axis(p.dy, size.height));
  }

  /// Records the drag state, arms auto-pan and starts or stops the ticker.
  void _trackDrag(Object data, Offset offset) {
    _dragData = data;
    _dragOffset = offset;
    final box = _viewer.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final depth = _panDepth(box.globalToLocal(_pointer), box.size);
    if (depth == Offset.zero) {
      _panArmed = true;
      _panTicker.stop();
    } else if (_panArmed && !_panTicker.isActive) {
      _lastPanTick = Duration.zero;
      _panTicker.start();
    }
  }

  /// Ends the drag tracking and auto-pan.
  void _endDrag() {
    _panTicker.stop();
    _panArmed = false;
    _dragData = null;
  }

  /// Grid px (relative to the field origin) of a global point, from the current
  /// controller matrix. The render box only reflects a pan next frame.
  Offset _gridAt(Offset global) {
    final box = _viewer.currentContext!.findRenderObject()! as RenderBox;
    final inverse = Matrix4.inverted(_ctrl.value);
    return MatrixUtils.transformPoint(inverse, box.globalToLocal(global));
  }

  /// One auto-pan frame: shifts the view toward the edge, clamped to the
  /// field, then refreshes the drop preview.
  void _panStep(Duration elapsed) {
    final dt = (elapsed - _lastPanTick).inMicroseconds / 1e6;
    _lastPanTick = elapsed;
    final data = _dragData;
    final box = _viewer.currentContext?.findRenderObject() as RenderBox?;
    if (data == null || box == null) {
      _panTicker.stop();
      return;
    }
    final depth = _panDepth(box.globalToLocal(_pointer), box.size);
    if (depth == Offset.zero) {
      _panTicker.stop();
      return;
    }
    final fieldPx = GridMath.spanToPx(gridLimit) * _scale;
    final m = _ctrl.value.clone();
    double pan(double t, double d, double viewport) {
      if (fieldPx <= viewport) return t;
      return (t - d * _panSpeed * dt).clamp(viewport - fieldPx, 0.0);
    }

    final tx = pan(m.storage[12], depth.dx, box.size.width);
    final ty = pan(m.storage[13], depth.dy, box.size.height);
    if (tx == m.storage[12] && ty == m.storage[13]) return;
    m.storage[12] = tx;
    m.storage[13] = ty;
    _ctrl.value = m;
    final grid = _gridAt(_dragOffset);
    if (data is ComponentTemplate) {
      widget.onDragOver?.call(data, grid);
    } else if (data is Component) {
      widget.onMoveOver?.call(data, grid);
    }
  }

  double get _scale => _ctrl.value.getMaxScaleOnAxis();

  /// Fits the components' extent plus a one-cell margin (at least 6x6 cells,
  /// centred on them) into [viewport], centred.
  Matrix4 _initialView(Size viewport) {
    final e = GridMath.extent(
      widget.remote.components.map((c) => (x: c.x, y: c.y, w: c.w, h: c.h)),
    );
    var left = gridLimit ~/ 2 - _minView ~/ 2;
    var top = left;
    var cols = _minView;
    var rows = _minView;
    if (e != null) {
      cols = math.max(_minView, e.right - e.left + 2);
      rows = math.max(_minView, e.bottom - e.top + 2);
      left = e.left - 1 - (cols - (e.right - e.left + 2)) ~/ 2;
      top = e.top - 1 - (rows - (e.bottom - e.top + 2)) ~/ 2;
    }
    final w = GridMath.spanToPx(cols);
    final h = GridMath.spanToPx(rows);
    final s = math
        .min(widget.maxScale, math.min(viewport.width / w, viewport.height / h))
        .clamp(_minScale(viewport), _viewerMaxScale)
        .toDouble();
    final cx = GridMath.cellToPx(left) + w / 2;
    final cy = GridMath.cellToPx(top) + h / 2;
    return Matrix4.identity()
      ..translateByDouble(
        viewport.width / 2 - cx * s,
        viewport.height / 2 - cy * s,
        0,
        1,
      )
      ..scaleByDouble(s, s, s, 1);
  }

  double _minScale(Size viewport) =>
      math.max(0.1, viewport.width / GridMath.spanToPx(gridLimit));

  Rect _rectOf(Component c) => GridMath.cellRect(c.x, c.y, c.w, c.h);

  /// Wraps [child] so a placed [c] can be dragged to a new grid position. The
  /// feedback keeps the current zoom and the grab point under the finger.
  Widget _draggable(Component c, Size size, Widget child) {
    if (widget.onMoveDrop == null) return child;
    final view = ComponentView(component: c);
    return Draggable<Component>(
      data: c,
      dragAnchorStrategy: (draggable, context, position) {
        final box = context.findRenderObject()! as RenderBox;
        return _moveAnchor = box.globalToLocal(position) * _scale;
      },
      // Built when the drag starts, so it reads the zoom at that moment.
      feedback: Builder(
        builder: (_) {
          final s = _scale;
          return Material(
            type: MaterialType.transparency,
            child: SizedBox(
              width: size.width * s,
              height: size.height * s,
              child: FittedBox(
                child: SizedBox.fromSize(size: size, child: view),
              ),
            ),
          );
        },
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: view),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final components = widget.remote.components;
    final colors = RemoteColors.of(context);
    final fieldPx = GridMath.spanToPx(gridLimit);
    final h = widget.highlight;

    Offset toGrid(Offset global) {
      final box = _box.currentContext?.findRenderObject() as RenderBox?;
      return box?.globalToLocal(global) ?? Offset.zero;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        if (!_initialised) {
          _initialised = true;
          _ctrl.value = _initialView(viewport);
        }
        return InteractiveViewer(
          key: _viewer,
          transformationController: _ctrl,
          constrained: false,
          boundaryMargin: EdgeInsets.zero,
          minScale: _minScale(viewport),
          maxScale: _viewerMaxScale,
          clipBehavior: Clip.hardEdge,
          child: DragTarget<Object>(
            onWillAcceptWithDetails: (d) =>
                d.data is ComponentTemplate || d.data is Component,
            onMove: (d) {
              final data = d.data;
              _trackDrag(data, d.offset);
              if (data is ComponentTemplate) {
                widget.onDragOver?.call(data, toGrid(d.offset));
              } else if (data is Component) {
                widget.onMoveOver?.call(data, toGrid(d.offset));
              }
            },
            onLeave: (_) {
              _endDrag();
              widget.onDragExit?.call();
            },
            onAcceptWithDetails: (d) {
              _endDrag();
              final data = d.data;
              if (data is ComponentTemplate) {
                widget.onDrop?.call(data, toGrid(d.offset));
              } else if (data is Component) {
                widget.onMoveDrop?.call(data, toGrid(d.offset));
              }
            },
            builder: (context, _, _) => SizedBox(
              key: _box,
              width: fieldPx,
              height: fieldPx,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: DotGridPainter(
                          columns: gridLimit,
                          rows: gridLimit,
                          color: colors.gridDot,
                        ),
                      ),
                    ),
                  ),
                  // Two passes: badges live in a second pass so they paint
                  // above neighbouring components (z-order). Each badge
                  // layer is inflated by _overhang and shares the jiggle
                  // pivot (same centre) with its component.
                  for (var i = 0; i < components.length; i++)
                    Positioned.fromRect(
                      rect: _rectOf(components[i]),
                      child: Jiggle(
                        key: ValueKey(components[i].id),
                        enabled: widget.deleting,
                        degrees: 1.5,
                        halfPhase: i.isOdd,
                        child: widget.deleting
                            ? BlankTapExclude(
                                child: IgnorePointer(
                                  child: ComponentView(
                                    component: components[i],
                                  ),
                                ),
                              )
                            : _draggable(
                                components[i],
                                _rectOf(components[i]).size,
                                GestureDetector(
                                  onLongPress:
                                      widget.onComponentLongPress == null
                                      ? null
                                      : () {
                                          // Same platform feedback as an
                                          // InkWell long press.
                                          unawaited(
                                            Feedback.forLongPress(context),
                                          );
                                          widget.onComponentLongPress!(
                                            components[i],
                                          );
                                        },
                                  child: ComponentView(
                                    component: components[i],
                                    onButtonTap: widget.onButtonEdit == null
                                        ? null
                                        : (b) => widget.onButtonEdit!(
                                            components[i],
                                            b,
                                          ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  if (widget.deleting)
                    for (var i = 0; i < components.length; i++)
                      Positioned.fromRect(
                        rect: _rectOf(components[i]).inflate(_overhang),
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
                                  semanticLabel: l10n.commonDeleteLabel(
                                    ComponentView.semanticName(
                                      l10n,
                                      components[i],
                                    ),
                                  ),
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
                      rect: GridMath.cellRect(h.x, h.y, h.w, h.h),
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
        );
      },
    );
  }
}
