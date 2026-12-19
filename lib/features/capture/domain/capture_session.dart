import 'package:remotify_ir/core/utils/pattern_match.dart';
import 'package:remotify_ir/features/capture/domain/capture_order.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';

enum CaptureStatus { capturing, finished, cancelled }

enum CaptureOutcome { inactive, invalid, debounced, conflict, accepted }

enum CaptureMark { waiting, current, captured, skipped }

/// A pattern matched another button; [number] is its 1-based Button Number.
typedef CaptureConflict = ({String buttonId, int number});

typedef CaptureStep = ({CaptureSession session, CaptureOutcome outcome});

/// Immutable state machine for capturing patterns button by button.
///
/// A wrong press considers every pattern on a different button (captured this
/// session or previously mapped). The current button's own old pattern is
/// replaced without confirmation. The controller saves [remote] after each
/// accepted step.
///
/// [index] is the in-order position. Tapping a button sets [jumpTarget]: it
/// becomes the current button, the next accepted press (or skip) goes to it,
/// and Capture then resumes at [index]. In-order advancing passes over buttons
/// already captured this session.
class CaptureSession {
  const CaptureSession._({
    required this.remote,
    required this.order,
    required this.index,
    required this.jumpTarget,
    required this.captured,
    required this.skipped,
    required this.conflict,
    required this.lastAcceptedAt,
    required this.status,
  });

  factory CaptureSession.start(Remote remote) {
    final order = List<String>.unmodifiable(
      captureOrder(remote).map((b) => b.id),
    );
    return CaptureSession._(
      remote: remote,
      order: order,
      index: 0,
      jumpTarget: null,
      captured: const {},
      skipped: const {},
      conflict: null,
      lastAcceptedAt: null,
      status: order.isEmpty ? CaptureStatus.finished : CaptureStatus.capturing,
    );
  }

  /// Working copy with the patterns captured so far applied.
  final Remote remote;
  final List<String> order;
  final int index;
  final String? jumpTarget;
  final Set<String> captured;
  final Set<String> skipped;
  final CaptureConflict? conflict;
  final DateTime? lastAcceptedAt;
  final CaptureStatus status;

  int get total => order.length;

  String? get _inOrderId => index < total ? order[index] : null;

  String? get currentButtonId => isActive ? (jumpTarget ?? _inOrderId) : null;

  /// Buttons captured or skipped this session.
  int get doneCount => {...captured, ...skipped}.length;

  int get position => index + 1 < total ? index + 1 : total;

  bool get isActive => status == CaptureStatus.capturing;

  /// 1-based Button Number.
  int numberOf(String buttonId) => order.indexOf(buttonId) + 1;

  CaptureMark markOf(String buttonId) {
    if (isActive && buttonId == currentButtonId) return CaptureMark.current;
    if (captured.contains(buttonId)) return CaptureMark.captured;
    if (skipped.contains(buttonId)) return CaptureMark.skipped;
    return CaptureMark.waiting;
  }

  /// Makes [buttonId] the current button out of order; the next accepted
  /// press goes to it, then Capture resumes at its in-order position.
  CaptureSession select(String buttonId) {
    if (!isActive || !order.contains(buttonId)) return this;
    if (buttonId == currentButtonId) return this;
    if (buttonId == _inOrderId) {
      return _copy(clearJump: true, clearConflict: true);
    }
    return _copy(jumpTarget: buttonId, clearConflict: true);
  }

  CaptureStep onPattern(IrPattern p, DateTime now) {
    if (!isActive) return (session: this, outcome: CaptureOutcome.inactive);
    if (!PatternMatch.isValid(p.pulses)) {
      return (session: this, outcome: CaptureOutcome.invalid);
    }
    if (PatternMatch.inDebounce(lastAcceptedAt, now)) {
      return (session: this, outcome: CaptureOutcome.debounced);
    }
    final current = currentButtonId;
    if (current == null) {
      return (session: this, outcome: CaptureOutcome.inactive);
    }
    final buttons = {for (final b in remote.allButtons) b.id: b};
    for (final id in order) {
      if (id == current) continue;
      final other = buttons[id]?.pattern;
      if (other != null && PatternMatch.matches(p.pulses, other.pulses)) {
        final next = _copy(conflict: (buttonId: id, number: numberOf(id)));
        return (session: next, outcome: CaptureOutcome.conflict);
      }
    }
    final next = _copy(
      remote: _applyPattern(current, p),
      captured: {...captured, current},
      skipped: {...skipped}..remove(current),
      clearConflict: true,
      clearJump: true,
      lastAcceptedAt: now,
      index: jumpTarget != null ? index : index + 1,
    );
    return (session: next._advanced(), outcome: CaptureOutcome.accepted);
  }

  CaptureSession skip() {
    final current = currentButtonId;
    if (current == null) return this;
    final jump = jumpTarget;
    if (jump != null) {
      return _copy(
        skipped: captured.contains(jump) ? skipped : {...skipped, jump},
        clearJump: true,
        clearConflict: true,
      )._advanced();
    }
    return _copy(
      skipped: {...skipped, current},
      clearConflict: true,
      index: index + 1,
    )._advanced();
  }

  CaptureSession finish() => _copy(status: CaptureStatus.finished);

  CaptureSession cancel() => _copy(status: CaptureStatus.cancelled);

  CaptureSession _advanced() {
    var i = index;
    while (i < total && captured.contains(order[i])) {
      i++;
    }
    return i >= total
        ? _copy(index: i, status: CaptureStatus.finished)
        : _copy(index: i);
  }

  /// Does not touch `updatedAt`.
  Remote _applyPattern(String buttonId, IrPattern p) {
    return remote.copyWith(
      components: [
        for (final c in remote.components)
          c.copyWith(
            buttons: [
              for (final b in c.buttons)
                b.id == buttonId ? b.copyWith(pattern: p) : b,
            ],
          ),
      ],
    );
  }

  CaptureSession _copy({
    Remote? remote,
    int? index,
    String? jumpTarget,
    bool clearJump = false,
    Set<String>? captured,
    Set<String>? skipped,
    CaptureConflict? conflict,
    bool clearConflict = false,
    DateTime? lastAcceptedAt,
    CaptureStatus? status,
  }) {
    return CaptureSession._(
      remote: remote ?? this.remote,
      order: order,
      index: index ?? this.index,
      jumpTarget: clearJump ? null : (jumpTarget ?? this.jumpTarget),
      captured: Set.unmodifiable(captured ?? this.captured),
      skipped: Set.unmodifiable(skipped ?? this.skipped),
      conflict: clearConflict ? null : (conflict ?? this.conflict),
      lastAcceptedAt: lastAcceptedAt ?? this.lastAcceptedAt,
      status: status ?? this.status,
    );
  }
}
