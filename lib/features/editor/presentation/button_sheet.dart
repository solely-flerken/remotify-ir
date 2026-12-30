import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/label_glyph.dart';
import 'package:remotify_ir/shared/widgets/app_sheet.dart';
import 'package:remotify_ir/shared/widgets/app_text_field.dart';

/// Edits the label, text and colour of [button]. Resolves to the edited button,
/// or null if the sheet was dismissed. Without [showColor] the colour row is
/// hidden and the colour kept, for buttons that don't show one.
Future<RemoteButton?> showButtonSheet(
  BuildContext context,
  RemoteButton button, {
  bool showColor = true,
}) {
  return showAppSheet<RemoteButton>(
    context,
    builder: (_) => _ButtonSheet(button: button, showColor: showColor),
  );
}

/// The sections of the label grid; every [Label] appears exactly once.
enum _LabelGroup {
  common([
    Label.none,
    Label.power,
    Label.mute,
    Label.volUp,
    Label.volDown,
    Label.chUp,
    Label.chDown,
    Label.input,
    Label.settings,
    Label.sleep,
    Label.timer,
    Label.bluetooth,
  ]),
  navigation([
    Label.up,
    Label.down,
    Label.left,
    Label.right,
    Label.ok,
    Label.back,
    Label.home,
    Label.menu,
    Label.exit,
    Label.options,
    Label.pageUp,
    Label.pageDown,
  ]),
  tv([
    Label.info,
    Label.guide,
    Label.channelList,
    Label.recall,
    Label.favourite,
    Label.teletext,
    Label.subtitles,
    Label.tv,
    Label.live,
    Label.apps,
    Label.search,
  ]),
  picture([
    Label.aspect,
    Label.pictureMode,
    Label.pip,
    Label.brighter,
    Label.dimmer,
  ]),
  playback([
    Label.play,
    Label.pause,
    Label.playPause,
    Label.stop,
    Label.rewind,
    Label.fastForward,
    Label.previous,
    Label.next,
    Label.record,
    Label.repeat,
  ]),
  numbers([
    Label.d0,
    Label.d1,
    Label.d2,
    Label.d3,
    Label.d4,
    Label.d5,
    Label.d6,
    Label.d7,
    Label.d8,
    Label.d9,
  ]),
  colours([Label.red, Label.green, Label.yellow, Label.blue]);

  const _LabelGroup(this.labels);

  final List<Label> labels;

  String title(AppLocalizations l10n) => switch (this) {
    common => l10n.buttonSheetGroupCommon,
    navigation => l10n.buttonSheetGroupNavigation,
    tv => l10n.buttonSheetGroupTv,
    picture => l10n.buttonSheetGroupPicture,
    playback => l10n.buttonSheetGroupPlayback,
    numbers => l10n.buttonSheetGroupNumbers,
    colours => l10n.buttonSheetGroupColours,
  };
}

class _ButtonSheet extends StatefulWidget {
  const _ButtonSheet({required this.button, required this.showColor});

  final RemoteButton button;
  final bool showColor;

  @override
  State<_ButtonSheet> createState() => _ButtonSheetState();
}

class _ButtonSheetState extends State<_ButtonSheet> {
  late Label _label = widget.button.label;
  late ButtonColor? _color = widget.button.color;
  late final _text = TextEditingController(text: widget.button.displayText);

  @override
  void initState() {
    super.initState();
    assert(() {
      final grouped = [for (final g in _LabelGroup.values) ...g.labels];
      return grouped.length == Label.values.length &&
          grouped.toSet().length == Label.values.length;
    }(), 'Label groups must list every Label once');
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Text only shows on the default label, so another label drops it.
  void _pickLabel(Label label) {
    if (label != Label.none) _text.clear();
    setState(() => _label = label);
  }

  /// Typing switches to the default label, so the text shows.
  void _changeText(String text) {
    if (_label == Label.none || text.trim().isEmpty) return;
    setState(() => _label = Label.none);
  }

  String? get _trimmedText {
    final text = _text.text.trim();
    return text.isNotEmpty ? text : null;
  }

  void _apply() {
    final text = _trimmedText;
    Navigator.of(context).pop(
      widget.button.copyWith(
        label: _label,
        text: text,
        clearText: text == null,
        color: _color,
        clearColor: _color == null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final (fill, glyph) = RemoteColors.of(context)
        .buttonColors(_label, widget.showColor ? _color : null);
    final sectionStyle = theme.textTheme.titleSmall;

    return AppSheet(
      title: l10n.buttonSheetTitle,
      actionLabel: l10n.commonDone,
      onAction: _apply,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ExcludeSemantics(
              child: ValueListenableBuilder(
                valueListenable: _text,
                builder: (context, _, _) => _ButtonFace(
                  size: 64,
                  label: _label,
                  text: _trimmedText,
                  fill: fill,
                  glyph: glyph,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.buttonSheetLabel, style: sectionStyle),
          _LabelGrid(selected: _label, onPick: _pickLabel),
          const SizedBox(height: 24),
          Text(l10n.buttonSheetText, style: sectionStyle),
          AppTextField(
            controller: _text,
            maxLength: maxButtonTextLength,
            onChanged: _changeText,
            hintText: l10n.buttonSheetTextHint,
          ),
          if (widget.showColor) ...[
            const SizedBox(height: 12),
            Text(l10n.buttonSheetColour, style: sectionStyle),
            const SizedBox(height: 12),
            _ColourRow(
              selected: _color,
              onPick: (color) => setState(() => _color = color),
            ),
          ],
        ],
      ),
    );
  }
}

class _LabelGrid extends StatelessWidget {
  const _LabelGrid({required this.selected, required this.onPick});

  final Label selected;
  final ValueChanged<Label> onPick;

  /// Tells apart labels that share a glyph (volume and channel +/−).
  static String? _caption(AppLocalizations l10n, Label label) =>
      switch (label) {
        Label.volUp || Label.volDown => l10n.buttonSheetCaptionVolume,
        Label.chUp || Label.chDown => l10n.buttonSheetCaptionChannel,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = RemoteColors.of(context);
    final groupStyle = MonoTextTheme.of(context).caps
        .copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in _LabelGroup.values) ...[
          const SizedBox(height: 12),
          Text(group.title(l10n), style: groupStyle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final label in group.labels)
                _Choice(
                  name: LabelGlyph.localizedLabel(l10n, label),
                  selected: label == selected,
                  radius: 12,
                  onTap: () => onPick(label),
                  child: _ButtonFace(
                    size: 40,
                    label: label,
                    caption: _caption(l10n, label),
                    fill: colors.buttonFill,
                    glyph: colors.onButton,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The colour swatches; null is the default fill.
class _ColourRow extends StatelessWidget {
  const _ColourRow({required this.selected, required this.onPick});

  final ButtonColor? selected;
  final ValueChanged<ButtonColor?> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    children: [
      for (final c in [null, ...ButtonColor.values]) _swatch(context, c),
    ],
  );

  Widget _swatch(BuildContext context, ButtonColor? color) {
    final theme = Theme.of(context);
    final colors = RemoteColors.of(context);
    final l10n = context.l10n;
    final name = switch (color) {
      null => l10n.buttonColorDefault,
      ButtonColor.red => l10n.labelRed,
      ButtonColor.orange => l10n.buttonColorOrange,
      ButtonColor.yellow => l10n.labelYellow,
      ButtonColor.green => l10n.labelGreen,
      ButtonColor.blue => l10n.labelBlue,
      ButtonColor.purple => l10n.buttonColorPurple,
      ButtonColor.white => l10n.buttonColorWhite,
    };
    return _Choice(
      name: name,
      selected: color == selected,
      size: 40,
      radius: 20,
      onTap: () => onPick(color),
      child: Container(
        width: 32,
        height: 32,
        decoration: ShapeDecoration(
          color: color == null
              ? colors.buttonFill
              : colors.buttonColorFill(color),
          shape: CircleBorder(
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: color == null
            ? Icon(Icons.format_color_reset, size: 18, color: colors.onButton)
            : null,
      ),
    );
  }
}

/// A selectable square cell, ringed while [selected].
class _Choice extends StatelessWidget {
  const _Choice({
    required this.name,
    required this.selected,
    required this.radius,
    required this.onTap,
    required this.child,
    this.size = 48,
  });

  final double size;
  final String name;
  final bool selected;
  final double radius;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                width: 2,
                color: selected ? cs.primary : Colors.transparent,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A small drawing of a remote button.
class _ButtonFace extends StatelessWidget {
  const _ButtonFace({
    required this.size,
    required this.label,
    required this.fill,
    required this.glyph,
    this.text,
    this.caption,
  });

  final double size;
  final Label label;
  final String? text;

  /// Small caps line under the glyph.
  final String? caption;
  final Color fill;
  final Color glyph;

  @override
  Widget build(BuildContext context) {
    final caption = this.caption;
    final glyphView = ButtonGlyph(label: label, text: text, color: glyph);
    final content = caption == null
        ? glyphView
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              glyphView,
              Text(
                caption,
                style: MonoTextTheme.of(context).caps.copyWith(color: glyph),
              ),
            ],
          );
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
      ),
      // Text pads and scales itself; glyphs are fitted here.
      child: text != null
          ? content
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(fit: BoxFit.scaleDown, child: content),
            ),
    );
  }
}
