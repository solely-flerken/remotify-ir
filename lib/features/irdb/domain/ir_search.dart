import 'package:remotify_ir/features/irdb/domain/ir_database.dart';
import 'package:remotify_ir/features/irdb/domain/ir_names.dart';

/// A device type with [devices] devices.
typedef IrTypeMatch = ({String type, int devices});

/// [brand], by [irDisplayName], with [devices] devices of [type].
typedef IrBrandMatch = ({String brand, String type, int devices});

/// What [IrSearch.search] found, each kind best first.
class IrSearchResult {
  const IrSearchResult({
    this.types = const [],
    this.brands = const [],
    this.devices = const [],
  });

  /// By device count.
  final List<IrTypeMatch> types;

  /// By device count.
  final List<IrBrandMatch> brands;

  /// By rank, then [deviceName].
  final List<IrDevice> devices;

  bool get isEmpty => types.isEmpty && brands.isEmpty && devices.isEmpty;
}

/// Finds types, brands and devices of an [IrDatabase] by free text.
///
/// Each word of a query must occur in what it finds, compared by [irNameKey]
/// so case, spaces and dashes don't matter ("bn5901315" finds
/// "BN59-01315J"). A type is matched by its name, a brand by its name and
/// its type's, a device by its brand, model and type. Built once per set of
/// devices and language, then cheap to query.
class IrSearch {
  /// Searches [devices]. [typeName] gives a device type's name in the user's
  /// language. With [rank], devices with a higher rank come first.
  IrSearch(
    Iterable<IrDevice> devices, {
    required String Function(String) typeName,
    int Function(IrDevice device)? rank,
  }) {
    final typeKeys = <String, String>{};
    final typeCounts = <String, int>{};
    final brands = <String, _Brand>{};
    for (final device in devices) {
      final type = device.type;
      final typeKey = typeKeys.putIfAbsent(
        type,
        () => irNameKey(typeName(type)),
      );
      typeCounts.update(type, (n) => n + 1, ifAbsent: () => 1);
      final brandKey = irNameKey(device.brand);
      brands
          .putIfAbsent(
            '$brandKey|$type',
            () => _Brand(irDisplayName(device.brand), type, brandKey + typeKey),
          )
          .devices++;
      _devices.add((
        device: device,
        key: brandKey + irNameKey(device.model) + typeKey,
        name: deviceName(device),
        rank: rank?.call(device) ?? 0,
      ));
    }
    _types = [
      for (final MapEntry(key: type, value: devices) in typeCounts.entries)
        (match: (type: type, devices: devices), key: typeKeys[type]!),
    ]..sort((a, b) => b.match.devices - a.match.devices);
    _brands = brands.values.toList()..sort((a, b) => b.devices - a.devices);
    _devices.sort(
      (a, b) => a.rank != b.rank
          ? b.rank - a.rank
          : a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }

  late final List<({IrTypeMatch match, String key})> _types;
  late final List<_Brand> _brands;
  final _devices = <({IrDevice device, String key, String name, int rank})>[];

  /// Empty for a query without letters or digits.
  IrSearchResult search(String query) {
    final words = [
      for (final word in query.split(_whitespace))
        if (irNameKey(word) case final key when key.isNotEmpty) key,
    ];
    if (words.isEmpty) return const IrSearchResult();
    bool matches(String key) => words.every(key.contains);
    return IrSearchResult(
      types: [
        for (final t in _types)
          if (matches(t.key)) t.match,
      ],
      brands: [
        for (final b in _brands)
          if (matches(b.key)) (brand: b.name, type: b.type, devices: b.devices),
      ],
      devices: [
        for (final d in _devices)
          if (matches(d.key)) d.device,
      ],
    );
  }
}

class _Brand {
  _Brand(this.name, this.type, this.key);

  final String name;
  final String type;
  final String key;
  int devices = 0;
}

final RegExp _whitespace = RegExp(r'\s+');
