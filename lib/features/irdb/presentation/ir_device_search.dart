import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/irdb/domain/ir_code.dart';
import 'package:remotify_ir/features/irdb/domain/ir_database.dart';
import 'package:remotify_ir/features/irdb/domain/ir_names.dart';
import 'package:remotify_ir/features/irdb/domain/ir_search.dart';
import 'package:remotify_ir/features/irdb/irdb_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/inline_alert.dart';

/// Most types and brands listed for a query; typing more finds the others.
const _maxTypes = 3;
const _maxBrands = 5;

/// What devices are picked for: a remote of [buttons] buttons, of which a
/// device's code set [fills] some with a signal.
typedef IrDeviceFit = ({int buttons, int Function(CodeSet codeSet) fills});

/// A search field over the IR database and its results, grouped by kind.
/// Picking a device calls [onPicked]; a type or brand narrows the query to
/// it. Loads the database itself, so it can sit in any screen or sheet.
class IrDeviceSearch extends ConsumerStatefulWidget {
  const IrDeviceSearch({super.key, required this.onPicked, this.fit});

  final ValueChanged<IrDevice> onPicked;

  /// Leaves out devices that fill none of its buttons and lists the rest
  /// best first.
  final IrDeviceFit? fit;

  @override
  ConsumerState<IrDeviceSearch> createState() => _IrDeviceSearchState();
}

class _IrDeviceSearchState extends ConsumerState<IrDeviceSearch> {
  final _query = TextEditingController();

  /// Built for [_searchKey]: a database and the language of its type names.
  IrSearch? _search;
  (IrDatabase, String)? _searchKey;

  /// [IrDeviceSearch.fit]'s fills by code set index, for [_searchKey]'s
  /// database.
  final _fills = <int, int>{};

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  IrSearch _searchFor(IrDatabase database) {
    final l10n = context.l10n;
    final key = (database, l10n.localeName);
    if (key != _searchKey) {
      if (key.$1 != _searchKey?.$1) _fills.clear();
      final fit = widget.fit;
      int fills(IrDevice device) =>
          _fills[device.set] ??= fit!.fills(database.codeSets[device.set]);
      _search = IrSearch(
        fit == null
            ? database.devices
            : database.devices.where((device) => fills(device) > 0),
        typeName: l10n.deviceTypeName,
        rank: fit == null ? null : fills,
      );
      _searchKey = key;
    }
    return _search!;
  }

  /// Replaces the query with [text], ready for another word.
  void _narrow(String text) {
    final query = '$text ';
    _query.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: cs.onSurface, width: 1.5),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TextField(
            controller: _query,
            autocorrect: false,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.devicePickerSearchHint,
              prefixIcon: const Icon(Icons.search),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: border,
              enabledBorder: border,
              focusedBorder: border,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: switch (ref.watch(irDatabaseProvider)) {
            AsyncData(:final value) => ValueListenableBuilder(
              valueListenable: _query,
              builder: (context, query, _) =>
                  _results(value, _searchFor(value).search(query.text)),
            ),
            AsyncError() => Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topCenter,
                child: InlineAlert(l10n.devicePickerLoadFailed),
              ),
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ],
    );
  }

  Widget _results(IrDatabase database, IrSearchResult result) {
    final l10n = context.l10n;
    if (result.isEmpty) {
      if (_query.text.trim().isEmpty) return const SizedBox.shrink();
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          l10n.devicePickerNoResults,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final items = <_Item>[
      if (result.types.isNotEmpty) _Heading(l10n.devicePickerTypes),
      for (final t in result.types.take(_maxTypes))
        _Row(
          title: l10n.deviceTypeName(t.type),
          detail: l10n.devicePickerModelCount(t.devices),
          onTap: () => _narrow(l10n.deviceTypeName(t.type)),
        ),
      if (result.brands.isNotEmpty) _Heading(l10n.devicePickerBrands),
      for (final b in result.brands.take(_maxBrands))
        _Row(
          title: b.brand,
          detail:
              '${l10n.deviceTypeName(b.type)} · '
              '${l10n.devicePickerModelCount(b.devices)}',
          onTap: () => _narrow('${b.brand} ${l10n.deviceTypeName(b.type)}'),
        ),
      if (result.devices.isNotEmpty) _Heading(l10n.devicePickerModels),
      for (final device in result.devices)
        _Row(
          title: deviceName(device),
          detail:
              '${l10n.deviceTypeName(device.type)} · ${_sizeOf(database, device)}',
          onTap: () => widget.onPicked(device),
        ),
    ];
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: items.length,
      itemBuilder: (context, i) => items[i],
    );
  }

  /// How many buttons [device] has, or with a fit, how many it fills.
  String _sizeOf(IrDatabase database, IrDevice device) {
    final l10n = context.l10n;
    return switch (widget.fit) {
      null => l10n.devicePickerCodeCount(database.codeSets[device.set].length),
      final fit => l10n.devicePickerFills(_fills[device.set]!, fit.buttons),
    };
  }
}

sealed class _Item extends StatelessWidget {
  const _Item();
}

class _Heading extends _Item {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
      child: Text(
        text,
        style: MonoTextTheme.of(context).caps
            .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _Row extends _Item {
  const _Row({required this.title, required this.detail, required this.onTap});

  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall!.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: muted),
          ],
        ),
      ),
    );
  }
}
