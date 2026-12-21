import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/l10n/l10n.dart';

/// Thin full-width progress bar; [value] is 0..1.
class CaptureProgressBar extends StatelessWidget {
  const CaptureProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.captureProgress,
      value: '${(value * 100).round()} %',
      child: SizedBox(
        height: 4,
        child: ColoredBox(
          color: cs.tertiaryContainer,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: value.clamp(0, 1)),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: SizedBox.expand(child: ColoredBox(color: cs.tertiary)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
