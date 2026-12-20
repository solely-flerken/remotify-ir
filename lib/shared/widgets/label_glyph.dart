import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

/// Renders the glyph for a [Label], coloured by the surrounding icon and text
/// themes.
class LabelGlyph extends StatelessWidget {
  const LabelGlyph({super.key, required this.label}) : text = null;

  /// Renders [text] in the same caps style as the word labels (MENU, BACK).
  const LabelGlyph.text(String this.text, {super.key}) : label = Label.none;

  final Label label;
  final String? text;

  static String semanticLabel(Label label) => switch (label) {
    Label.none => 'Unlabelled',
    Label.power => 'Power',
    Label.mute => 'Mute',
    Label.volUp => 'Volume up',
    Label.volDown => 'Volume down',
    Label.chUp => 'Channel up',
    Label.chDown => 'Channel down',
    Label.up => 'Up',
    Label.down => 'Down',
    Label.left => 'Left',
    Label.right => 'Right',
    Label.ok => 'OK',
    Label.back => 'Back',
    Label.home => 'Home',
    Label.menu => 'Menu',
    Label.exit => 'Exit',
    Label.settings => 'Settings',
    Label.play => 'Play',
    Label.pause => 'Pause',
    Label.playPause => 'Play/pause',
    Label.stop => 'Stop',
    Label.rewind => 'Rewind',
    Label.fastForward => 'Fast forward',
    Label.previous => 'Previous',
    Label.next => 'Next',
    Label.record => 'Record',
    Label.d0 => 'Digit 0',
    Label.d1 => 'Digit 1',
    Label.d2 => 'Digit 2',
    Label.d3 => 'Digit 3',
    Label.d4 => 'Digit 4',
    Label.d5 => 'Digit 5',
    Label.d6 => 'Digit 6',
    Label.d7 => 'Digit 7',
    Label.d8 => 'Digit 8',
    Label.d9 => 'Digit 9',
    Label.red => 'Red',
    Label.green => 'Green',
    Label.yellow => 'Yellow',
    Label.blue => 'Blue',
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
