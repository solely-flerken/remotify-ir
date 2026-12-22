import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/l10n/l10n.dart';

/// What is printed on a button: [text] if given, else the glyph of [label].
class ButtonGlyph extends StatelessWidget {
  const ButtonGlyph({
    super.key,
    required this.label,
    required this.color,
    this.text,
  });

  final Label label;
  final String? text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    return IconTheme(
      data: IconThemeData(color: color),
      child: DefaultTextStyle(
        style: TextStyle(color: color),
        child: text == null
            ? LabelGlyph(label: label)
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LabelGlyph.text(text),
                ),
              ),
      ),
    );
  }
}

/// Renders the glyph for a [Label], coloured by the surrounding icon and text
/// themes.
class LabelGlyph extends StatelessWidget {
  const LabelGlyph({super.key, required this.label}) : text = null;

  /// Renders [text] in the same caps style as the word labels (MENU, BACK).
  const LabelGlyph.text(String this.text, {super.key}) : label = Label.none;

  final Label label;
  final String? text;

  static String localizedLabel(AppLocalizations l10n, Label label) =>
      switch (label) {
        Label.none => l10n.labelNone,
        Label.power => l10n.labelPower,
        Label.mute => l10n.labelMute,
        Label.volUp => l10n.labelVolUp,
        Label.volDown => l10n.labelVolDown,
        Label.chUp => l10n.labelChUp,
        Label.chDown => l10n.labelChDown,
        Label.up => l10n.labelUp,
        Label.down => l10n.labelDown,
        Label.left => l10n.labelLeft,
        Label.right => l10n.labelRight,
        Label.ok => l10n.labelOk,
        Label.back => l10n.labelBack,
        Label.home => l10n.labelHome,
        Label.menu => l10n.labelMenu,
        Label.exit => l10n.labelExit,
        Label.settings => l10n.labelSettings,
        Label.play => l10n.labelPlay,
        Label.pause => l10n.labelPause,
        Label.playPause => l10n.labelPlayPause,
        Label.stop => l10n.labelStop,
        Label.rewind => l10n.labelRewind,
        Label.fastForward => l10n.labelFastForward,
        Label.previous => l10n.labelPrevious,
        Label.next => l10n.labelNext,
        Label.record => l10n.labelRecord,
        Label.d0 ||
        Label.d1 ||
        Label.d2 ||
        Label.d3 ||
        Label.d4 ||
        Label.d5 ||
        Label.d6 ||
        Label.d7 ||
        Label.d8 ||
        Label.d9 => l10n.labelDigit(label.index - Label.d0.index),
        Label.red => l10n.labelRed,
        Label.green => l10n.labelGreen,
        Label.yellow => l10n.labelYellow,
        Label.blue => l10n.labelBlue,
        Label.input => l10n.labelInput,
        Label.info => l10n.labelInfo,
        Label.guide => l10n.labelGuide,
        Label.channelList => l10n.labelChannelList,
        Label.recall => l10n.labelRecall,
        Label.teletext => l10n.labelTeletext,
        Label.subtitles => l10n.labelSubtitles,
        Label.sleep => l10n.labelSleep,
        Label.favourite => l10n.labelFavourite,
        Label.aspect => l10n.labelAspect,
        Label.pictureMode => l10n.labelPictureMode,
        Label.pip => l10n.labelPip,
        Label.tv => l10n.labelTv,
        Label.apps => l10n.labelApps,
        Label.options => l10n.labelOptions,
        Label.search => l10n.labelSearch,
        Label.pageUp => l10n.labelPageUp,
        Label.pageDown => l10n.labelPageDown,
        Label.repeat => l10n.labelRepeat,
        Label.live => l10n.labelLive,
        Label.bluetooth => l10n.labelBluetooth,
        Label.brighter => l10n.labelBrighter,
        Label.dimmer => l10n.labelDimmer,
        Label.timer => l10n.labelTimer,
      };

  @override
  Widget build(BuildContext context) {
    final colors = RemoteColors.of(context);
    final iconColor = IconTheme.of(context).color;
    final text = this.text;
    if (text != null) return _caps(context, text);
    switch (label) {
      case Label.none:
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: CircleBorder(
              side: BorderSide(color: iconColor ?? colors.onButton, width: 1.5),
            ),
          ),
          child: const SizedBox(width: 8, height: 8),
        );
      case Label.power:
        return const Icon(Icons.power_settings_new, size: 20);
      case Label.volUp:
      case Label.chUp:
        return const Icon(Icons.add, size: 18);
      case Label.volDown:
      case Label.chDown:
        return const Icon(Icons.remove, size: 18);
      case Label.up:
        return const Icon(Icons.keyboard_arrow_up, size: 20);
      case Label.down:
        return const Icon(Icons.keyboard_arrow_down, size: 20);
      case Label.left:
        return const Icon(Icons.keyboard_arrow_left, size: 20);
      case Label.right:
        return const Icon(Icons.keyboard_arrow_right, size: 20);
      case Label.mute:
        return const Icon(Icons.volume_off, size: 18);
      case Label.settings:
        return const Icon(Icons.settings, size: 18);
      case Label.play:
        return const Icon(Icons.play_arrow, size: 18);
      case Label.pause:
        return const Icon(Icons.pause, size: 18);
      case Label.stop:
        return const Icon(Icons.stop, size: 18);
      case Label.playPause:
        return const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_arrow, size: 14),
            Icon(Icons.pause, size: 14),
          ],
        );
      case Label.rewind:
        return const Icon(Icons.fast_rewind, size: 18);
      case Label.fastForward:
        return const Icon(Icons.fast_forward, size: 18);
      case Label.previous:
        return const Icon(Icons.skip_previous, size: 18);
      case Label.next:
        return const Icon(Icons.skip_next, size: 18);
      case Label.record:
        return Icon(Icons.fiber_manual_record, size: 18, color: colors.keyRed);
      case Label.ok:
        return _caps(context, 'OK');
      case Label.back:
        return _caps(context, 'BACK');
      case Label.home:
        return _caps(context, 'HOME');
      case Label.menu:
        return _caps(context, 'MENU');
      case Label.exit:
        return _caps(context, 'EXIT');
      case Label.d0:
        return _digit(context, '0');
      case Label.d1:
        return _digit(context, '1');
      case Label.d2:
        return _digit(context, '2');
      case Label.d3:
        return _digit(context, '3');
      case Label.d4:
        return _digit(context, '4');
      case Label.d5:
        return _digit(context, '5');
      case Label.d6:
        return _digit(context, '6');
      case Label.d7:
        return _digit(context, '7');
      case Label.d8:
        return _digit(context, '8');
      case Label.d9:
        return _digit(context, '9');
      case Label.red:
        return _dot(colors.keyRed);
      case Label.green:
        return _dot(colors.keyGreen);
      case Label.yellow:
        return _dot(colors.keyYellow);
      case Label.blue:
        return _dot(colors.keyBlue);
      case Label.input:
        return const Icon(Icons.input, size: 18);
      case Label.info:
        return const Icon(Icons.info_outline, size: 18);
      case Label.guide:
        return const Icon(Icons.view_list, size: 18);
      case Label.channelList:
        return const Icon(Icons.list, size: 18);
      case Label.recall:
        return const Icon(Icons.history, size: 18);
      case Label.teletext:
        return const Icon(Icons.article, size: 18);
      case Label.subtitles:
        return const Icon(Icons.subtitles, size: 18);
      case Label.sleep:
        return const Icon(Icons.bedtime, size: 18);
      case Label.favourite:
        return const Icon(Icons.star_border, size: 18);
      case Label.aspect:
        return const Icon(Icons.aspect_ratio, size: 18);
      case Label.pictureMode:
        return const Icon(Icons.image, size: 18);
      case Label.pip:
        return const Icon(Icons.picture_in_picture, size: 18);
      case Label.tv:
        return const Icon(Icons.tv, size: 18);
      case Label.apps:
        return const Icon(Icons.apps, size: 18);
      case Label.options:
        return const Icon(Icons.more_horiz, size: 18);
      case Label.search:
        return const Icon(Icons.search, size: 18);
      case Label.pageUp:
        return const Icon(Icons.keyboard_double_arrow_up, size: 20);
      case Label.pageDown:
        return const Icon(Icons.keyboard_double_arrow_down, size: 20);
      case Label.repeat:
        return const Icon(Icons.repeat, size: 18);
      case Label.live:
        return const Icon(Icons.live_tv, size: 18);
      case Label.bluetooth:
        return const Icon(Icons.bluetooth, size: 18);
      case Label.brighter:
        return const Icon(Icons.brightness_high, size: 18);
      case Label.dimmer:
        return const Icon(Icons.brightness_low, size: 18);
      case Label.timer:
        return const Icon(Icons.timer, size: 18);
    }
  }

  Widget _caps(BuildContext context, String text) {
    final style = DefaultTextStyle.of(context).style;
    return Text(
      text,
      style: MonoTextTheme.of(context).caps.copyWith(color: style.color),
    );
  }

  Widget _digit(BuildContext context, String text) {
    final style = DefaultTextStyle.of(context).style;
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: style.color),
    );
  }

  Widget _dot(Color color) => DecoratedBox(
    decoration: ShapeDecoration(color: color, shape: const CircleBorder()),
    child: const SizedBox(width: 10, height: 10),
  );
}
