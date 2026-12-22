import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/label_glyph.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_layout.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_button_view.dart';

class ComponentView extends StatelessWidget {
  const ComponentView({
    super.key,
    required this.component,
    this.buttonStateOf,
    this.onButtonTap,
    this.onButtonPressStart,
    this.onButtonPressEnd,
  });

  final Component component;
  final ButtonVisualState Function(RemoteButton)? buttonStateOf;
  final ValueChanged<RemoteButton>? onButtonTap;
  final ValueChanged<RemoteButton>? onButtonPressStart;
  final ValueChanged<RemoteButton>? onButtonPressEnd;

  /// Spoken name of a component, e.g. for delete labels.
  static String semanticName(AppLocalizations l10n, Component c) =>
      switch (c.type) {
        ComponentType.single => l10n.componentSingle(
          c.buttons.first.displayText ??
              LabelGlyph.localizedLabel(l10n, c.buttons.first.label),
        ),
        ComponentType.power => l10n.componentPower,
        ComponentType.numberPad => l10n.componentNumberPad,
        ComponentType.dPad => l10n.componentDPad,
        ComponentType.rocker => l10n.componentRocker,
        ComponentType.mediaRow => l10n.componentMediaRow,
        ComponentType.transportRow => l10n.componentTransportRow,
        ComponentType.navRow => l10n.componentNavRow,
        ComponentType.colorRow => l10n.componentColorRow,
      };

  @override
  Widget build(BuildContext context) {
    final colors = RemoteColors.of(context);
    final mono = MonoTextTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final layouts = layoutComponent(component, size);
        final middle = rockerMiddleLabel(component, size);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (component.type == ComponentType.dPad)
              Positioned.fromRect(
                rect: dPadRingRect(size),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.ringFill,
                    shape: const CircleBorder(),
                  ),
                ),
              ),
            if (component.type == ComponentType.rocker) ...[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.ringFill,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(rockerBodyRadius),
                    ),
                  ),
                ),
              ),
              if (middle != null)
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: Center(
                      child: Text(
                        middle,
                        style: mono.caps.copyWith(color: colors.ringLabel),
                      ),
                    ),
                  ),
                ),
            ],
            for (var i = 0; i < component.buttons.length; i++)
              RemoteButtonView(
                key: ValueKey(component.buttons[i].id),
                button: component.buttons[i],
                layout: layouts[i],
                onRing:
                    component.type == ComponentType.dPad ||
                    component.type == ComponentType.rocker,
                state:
                    buttonStateOf?.call(component.buttons[i]) ??
                    ButtonVisualState.normal,
                onTap: onButtonTap == null
                    ? null
                    : () => onButtonTap!(component.buttons[i]),
                onPressStart: onButtonPressStart == null
                    ? null
                    : () => onButtonPressStart!(component.buttons[i]),
                onPressEnd: onButtonPressEnd == null
                    ? null
                    : () => onButtonPressEnd!(component.buttons[i]),
              ),
          ],
        );
      },
    );
  }
}
