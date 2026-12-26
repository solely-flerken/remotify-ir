import 'package:remotify_ir/features/remotes/domain/label.dart';

/// Keys are in [normaliseIrName] form. Discrete (`power_on`) and ambiguous
/// (`zoom`, lone `+`) names are deliberately absent.
const Map<Label, List<String>> _aliases = {
  Label.power: [
    'power', 'pwr', 'powertoggle', 'poweronoff', 'onoff', //
    'standby', 'tvpower', 'powertv',
  ],
  Label.mute: ['mute', 'muting', 'volmute'],
  Label.volUp: ['volup', 'vup', 'tvvolup'],
  Label.volDown: ['voldown', 'volmin', 'vdown', 'tvvoldown'],
  Label.chUp: ['chup', 'chnext'],
  Label.chDown: ['chdown', 'chprev'],
  Label.up: ['up', 'arrowup', 'uparrow', 'dpadup', 'cursorup', 'navup'],
  Label.down: [
    'down', 'arrowdown', 'downarrow', 'dpaddown', 'cursordown', 'navdown', //
  ],
  Label.left: [
    'left', 'arrowleft', 'leftarrow', 'dpadleft', 'cursorleft', 'navleft', //
  ],
  Label.right: [
    'right', 'arrowright', 'rightarrow', 'dpadright', 'cursorright', //
    'navright',
  ],
  Label.ok: ['ok', 'okay', 'enter', 'ent', 'select', 'sel', 'center'],
  Label.back: ['back', 'return'],
  Label.home: ['home'],
  Label.menu: ['menu'],
  Label.exit: ['exit', 'esc', 'quit'],
  Label.settings: ['settings', 'setting', 'setup'],
  Label.play: ['play'],
  Label.pause: ['pause'],
  Label.playPause: ['playpause', 'pauseplay', 'playpa'],
  Label.stop: ['stop'],
  Label.rewind: [
    'rewind', 'rew', 'rwd', 'fastrewind', 'fastback', 'fastbackward', //
    'fastba', 'backward', 'backwards',
  ],
  Label.fastForward: [
    'fastforward', 'ff', 'ffw', 'ffwd', 'fwd', 'forward', 'foward', //
    'fastfwd', 'fastfo',
  ],
  Label.previous: [
    'prev', 'previous', 'skipback', 'skipbackward', 'skipbackwards', //
    'skipbk', 'skipbck', 'prevtrack', 'previoustrack', 'prevchapter',
  ],
  Label.next: [
    'next', 'skipfwd', 'skipforward', 'nexttrack', 'nextchapter', //
  ],
  Label.record: ['rec', 'record'],
  Label.red: ['red', 'ared'],
  Label.green: ['green', 'bgreen'],
  Label.yellow: ['yellow', 'cyellow'],
  Label.blue: ['blue', 'dblue'],
  Label.input: [
    'input', 'source', 'sources', 'src', 'inputsource', 'inputselect', //
    'av', 'tvav', 'tvinput', 'tvvideo',
  ],
  Label.info: ['info', 'information', 'display', 'disp'],
  Label.guide: ['guide', 'epg', 'tvguide'],
  Label.channelList: ['list', 'chlist'],
  Label.recall: [
    'recall', 'last', 'lastch', 'lastview', 'prech', 'prevch', //
    'prevchannel', 'flashback', 'jump',
  ],
  Label.teletext: ['text', 'teletext', 'ttx', 'txt'],
  Label.subtitles: ['subtitle', 'subtitles', 'sub', 'subt', 'sttl', 'cc'],
  Label.sleep: ['sleep', 'sleeptimer'],
  Label.favourite: ['fav', 'favs', 'favorite', 'favorites', 'favourite'],
  Label.aspect: [
    'aspect', 'aspectratio', 'ratio', 'psize', 'picsize', 'screensize', //
  ],
  Label.pictureMode: ['picture', 'picturemode', 'pmode', 'picmode', 'pic'],
  Label.pip: ['pip'],
  Label.tv: ['tv'],
  Label.apps: ['apps', 'app', 'smart', 'smarthub'],
  Label.options: ['options', 'option', 'opt', 'tools', 'quickmenu', 'qmenu'],
  Label.search: ['search', 'find'],
  Label.pageUp: ['pageup', 'pgup'],
  Label.pageDown: ['pagedown', 'pgdown'],
  Label.repeat: ['repeat', 'loop'],
  Label.live: ['live', 'livetv'],
  Label.bluetooth: ['bluetooth', 'bt', 'btpair'],
  Label.brighter: ['brighter', 'brighten', 'brightup', 'brightnessup'],
  Label.dimmer: ['dimmer', 'dim', 'darker', 'brightdown', 'brightnessdown'],
  Label.timer: ['timer', 'offtimer'],
};

/// Second meanings of names with a primary label above: remotes without arrow
/// keys or seek buttons name volume `up`/`down` and tracks `back`/`forward`.
const Map<Label, List<String>> _fallbackAliases = {
  Label.volUp: ['up'],
  Label.volDown: ['down'],
  Label.previous: ['back', 'backward', 'backwards'],
  Label.next: ['forward', 'foward', 'fwd'],
};

final Map<String, Label> _fallbackLabelByName = {
  for (final entry in _fallbackAliases.entries)
    for (final alias in entry.value) alias: entry.key,
};

final Map<String, Label> _labelByName = {
  for (final entry in _aliases.entries)
    for (final alias in entry.value) alias: entry.key,
  for (var digit = 0; digit <= 9; digit++)
    for (final prefix in ['', 'num', 'number', 'digit'])
      '$prefix$digit': Label.values.byName('d$digit'),
};

/// Only after a letter or digit, so `-/--` (two-digit entry) stays unmapped.
final RegExp _trailingSign = RegExp(r'(?<=[a-z0-9][\s_./-]*)[+-]$');
final RegExp _separators = RegExp(r'[\s_\-./]');

/// Only before a suffix that marks it as channel, so `prevch` is left alone.
final RegExp _leadingChannel = RegExp(
  r'^(channel|chan|program|prog|pr)'
  r'(?=(up|down|dn|dwn|plus|minus|next|prev|list)$)',
);

/// Applied in order.
final List<(RegExp, String)> _endings = [
  (RegExp(r'(?<=.)key$'), ''),
  (RegExp(r'(?<=.)plus$'), 'up'),
  (RegExp(r'(?<=.)(minus|dn|dwn)$'), 'down'),
];

Label? labelForIrName(String name) =>
    labelForNormalisedIrName(normaliseIrName(name));

/// [labelForIrName] for a name already in [normaliseIrName] form.
Label? labelForNormalisedIrName(String name) => _labelByName[name];

/// The second meaning of a name already in [normaliseIrName] form, for when a
/// remote has no button with its primary label.
Label? fallbackLabelForNormalisedIrName(String name) =>
    _fallbackLabelByName[name];

/// Normalised names by name: the database repeats the same few names often.
final Map<String, String> _normalised = {};

String normaliseIrName(String name) =>
    _normalised[name] ??= _normaliseIrName(name);

String _normaliseIrName(String name) {
  var result = name
      .trim()
      .toLowerCase()
      .replaceFirstMapped(_trailingSign, (m) => m[0] == '+' ? 'up' : 'down')
      .replaceAll(_separators, '')
      .replaceFirst('volume', 'vol')
      .replaceFirst(_leadingChannel, 'ch');
  for (final (ending, canonical) in _endings) {
    result = result.replaceFirst(ending, canonical);
  }
  return result;
}
