import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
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
  });

  final Remote remote;
  final RemoteViewMode mode;
  final ButtonVisualState Function(RemoteButton)? buttonStateOf;
  final ValueChanged<RemoteButton>? onButtonTap;
  final ValueChanged<RemoteButton>? onButtonPressStart;
  final ValueChanged<RemoteButton>? onButtonPressEnd;
  final double maxScale;

  @override
  Widget build(BuildContext context) {
    if (mode == RemoteViewMode.edit) return _buildEdit(context);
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

  Widget _buildEdit(BuildContext context) {
    final components = remote.components;
    final b = GridMath.gridBounds(
      components.map((c) => (x: c.x, y: c.y, w: c.w, h: c.h)),
      columns: gridColumns,
    );
    final columns = b.right - b.left;
    final rows = b.bottom - b.top;
    final dw = GridMath.spanToPx(columns);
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
                  Positioned.fill(
                    child: CustomPaint(
                      painter: DotGridPainter(
                        columns: columns,
                        rows: rows,
                        color: RemoteColors.of(context).gridDot,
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
