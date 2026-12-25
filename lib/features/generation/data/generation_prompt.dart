import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/component_spec.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/device_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// Schema value of "no colour" in the `colors` array.
const String noButtonColor = 'default';

/// Schema value of "device type unclear".
const String unknownDeviceType = 'unknown';

List<String> _names(List<Enum> values) => [for (final v in values) v.name];

/// JSON schema for the model's output (structured outputs). Only features the
/// API supports: no minimum/maximum, every object closed and fully required.
Map<String, Object?> buildGenerationSchema() => {
  'type': 'object',
  'additionalProperties': false,
  'required': ['name', 'brand', 'model', 'deviceType', 'components'],
  'properties': {
    'name': {'type': 'string', 'description': 'Short name for the remote.'},
    'brand': {
      'type': 'string',
      'description':
          'Brand exactly as printed on the remote, "" if none is visible.',
    },
    'model': {
      'type': 'string',
      'description':
          'Model number exactly as printed on the remote, "" if none is '
          'visible.',
    },
    'deviceType': {
      'type': 'string',
      'description': 'The kind of device the remote controls.',
      'enum': [...deviceTypes, unknownDeviceType],
    },
    'components': {
      'type': 'array',
      'items': {
        'type': 'object',
        'additionalProperties': false,
        'required': [
          'type',
          'x',
          'y',
          'w',
          'h',
          'shape',
          'labels',
          'texts',
          'colors',
        ],
        'properties': {
          'type': {'type': 'string', 'enum': _names(ComponentType.values)},
          'x': {
            'type': 'integer',
            'description': 'Column of the top-left cell, from 0.',
          },
          'y': {
            'type': 'integer',
            'description': 'Row of the top-left cell, from 0.',
          },
          'w': {'type': 'integer', 'description': 'Width in cells.'},
          'h': {'type': 'integer', 'description': 'Height in cells.'},
          'shape': {'type': 'string', 'enum': _names(ButtonShape.values)},
          'labels': {
            'type': 'array',
            'description': "One label per button, in the type's button order.",
            'items': {'type': 'string', 'enum': _names(Label.values)},
          },
          'texts': {
            'type': 'array',
            'description':
                'One per button, in order: the short text printed on the '
                'button when its label is none (max $maxButtonTextLength '
                'characters), otherwise "".',
            'items': {'type': 'string'},
          },
          'colors': {
            'type': 'array',
            'description':
                "One per button, in order: the button's fill colour if it is "
                'clearly coloured on the remote, otherwise '
                '"$noButtonColor".',
            'items': {
              'type': 'string',
              'enum': [noButtonColor, ..._names(ButtonColor.values)],
            },
          },
        },
      },
    },
  },
};

/// Instruction text sent after the image.
String buildGenerationPrompt({required int columns}) {
  return '''
You are looking at a photo of a TV-style IR remote control. Describe it as a layout for an on-screen copy of this remote.

${_layoutRules(columns)}
- name: a short name from any brand or model text visible on the remote (for example "Samsung TV"), or else a generic one like "TV Remote".
- brand, model: copy them exactly as printed on the remote. Never guess or infer them from the design; leave "" when not legible.
- deviceType: what the remote controls; $unknownDeviceType if unclear.
- If the photo doesn't show a remote control, return an empty components list.
''';
}

/// Instruction text for refining an earlier layout against the photo.
/// [currentLayoutJson] is the layout in the output schema's shape; a blank
/// [note] means just re-check the layout.
String buildRefinePrompt({
  required int columns,
  required String currentLayoutJson,
  String? note,
}) {
  final trimmed = note?.trim() ?? '';
  final task = trimmed.isEmpty
      ? "Check every button's position, size, type, label, text and colour "
            'against the photo. Fix what is wrong, add buttons you missed '
            'and remove buttons that are not on the remote.'
      : 'The user asks for this change; apply it while keeping the rest '
            'correct: $trimmed';
  return '''
You are looking at a photo of a TV-style IR remote control. This is the current layout for it, in the output format (made from this photo earlier, possibly edited by the user since):
$currentLayoutJson

Compare the layout carefully with the photo and return the complete corrected layout: every component, not just the changes. Keep what is already right.

$task

${_layoutRules(columns)}
- name: any short name; brand and model: ""; deviceType: $unknownDeviceType. All four are ignored.
''';
}

/// The grid, component types and rules shared by generation and refinement.
String _layoutRules(int columns) {
  final types = [for (final t in ComponentType.values) _describeType(t)]
      .join('\n');
  final multi = ComponentType.values
      .where((t) => ComponentSpec.of(t).buttonCount > 1)
      .map((t) => t.name)
      .join(', ');
  final labels = _names(Label.values).join(', ');
  final shapes = _names(ButtonShape.values).join(', ');
  final colors = _names(ButtonColor.values).join(', ');
  return '''
The layout is a grid of square cells, at most $columns columns wide, with as many rows as needed. Use only as many columns as the remote needs (usually the number of buttons in its widest row). An ordinary button takes one cell, and buttons next to each other on the remote go in neighbouring cells, with no empty cell between them. Each component has a top-left cell (x = column, y = row, both starting at 0) and a size (w columns by h rows), in whole cells. x + w must not be more than $columns, and components must not overlap.

Use only these component types. Each has a fixed list of buttons, and its "labels" must give exactly one label per button, in this order:
$types

Rules:
- Anything that isn't one of the multi-button types ($multi) becomes a ${ComponentType.single.name}: one component per physical button.
- Pick each button's label only from this list: $labels. Use ${Label.none.name} if nothing fits the button's function.
- texts: only for buttons whose label is ${Label.none.name} and that show printed text or a clear abbreviation. Keep it as printed, up to $maxButtonTextLength characters (for example "DIM", "AUTO", "FLASH"). Use "" everywhere else.
- colors: one of $noButtonColor, $colors. Set a colour only when the button body itself is clearly coloured (for example a red power key, or coloured mode keys on an LED remote). Never for the standard red/green/yellow/blue key row; that is the ${ComponentType.colorRow.name} type. Use $noButtonColor otherwise.
- shape is the button shape, one of: $shapes.
- Keep the physical arrangement: the top of the remote is row 0, and buttons side by side on the remote share a row.
- Keep button sizes true to the remote, never stretched to fill the width: a ${ComponentType.single.name} or ${ComponentType.power.name} is 1x1, or 2x1 only when it is clearly about twice as wide as an ordinary button. Leave an empty cell only where the remote has a clear gap at least one button wide. A row with fewer buttons than the widest row may be centred under it.
- Include every button you can see, and don't invent buttons that aren't there.''';
}

String _describeType(ComponentType type) {
  final spec = ComponentSpec.of(type);
  final what = switch (type) {
    ComponentType.single => 'one button with any function',
    ComponentType.power => 'the power button',
    ComponentType.numberPad =>
      'digits 1 to 9 in a 3x3 grid with 0 centred below',
    ComponentType.dPad =>
      'arrow ring (up, left, right, down) around a centre OK button',
    ComponentType.rocker =>
      'a vertical up/down pair such as volume or channel; labels are usually '
          '${Label.volUp.name}, ${Label.volDown.name} or '
          '${Label.chUp.name}, ${Label.chDown.name}',
    ComponentType.mediaRow => 'a row of rewind, play/pause and fast forward',
    ComponentType.transportRow => 'a row of previous, stop, record and next',
    ComponentType.navRow => 'a row of back, home and menu',
    ComponentType.colorRow => 'the row of four coloured buttons',
  };
  return '- ${type.name}: $what. Buttons: ${spec.slots.join(', ')}. '
      'At least ${spec.minW}x${spec.minH} cells.';
}
