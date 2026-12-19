import 'package:remotify_ir/core/utils/button_order.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// Buttons of [r] in capture order: components in reading order, and within a
/// component the buttons keep their ComponentSpec slot order.
List<RemoteButton> captureOrder(Remote r) => sortByReadingOrder(
  r.components,
  x: (c) => c.x,
  y: (c) => c.y,
).expand((c) => c.buttons).toList();
