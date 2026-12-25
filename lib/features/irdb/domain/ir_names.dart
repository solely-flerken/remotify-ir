import 'package:remotify_ir/features/irdb/domain/ir_database.dart';

final RegExp _nonAlphanumeric = RegExp('[^a-z0-9]+');

/// [name] lowercase, letters and digits only: one key for each spelling of a
/// brand or model.
String irNameKey(String name) =>
    name.toLowerCase().replaceAll(_nonAlphanumeric, '');

final RegExp _separators = RegExp(r'[\s_]+');

/// [name] as the user reads it: underscores as spaces, single spaced.
String irDisplayName(String name) => name.replaceAll(_separators, ' ').trim();

/// [device]'s model as the user reads it, without a leading brand
/// ("Edifier_R1280DB" -> "R1280DB").
String modelName(IrDevice device) {
  final model = irDisplayName(device.model);
  final rest = _afterBrand(model, irDisplayName(device.brand));
  return rest == null || rest.isEmpty ? model : rest;
}

/// The brand and [modelName] together, the brand once ("Edifier R1280DB",
/// "Onkyo").
String deviceName(IrDevice device) {
  final model = irDisplayName(device.model);
  final brand = irDisplayName(device.brand);
  return _afterBrand(model, brand) != null ? model : '$brand $model';
}

/// What follows [brand] at the start of [name], trimmed; null when [name]
/// doesn't start with it as a whole word.
String? _afterBrand(String name, String brand) {
  if (!name.toLowerCase().startsWith(brand.toLowerCase())) return null;
  final rest = name.substring(brand.length);
  return rest.isEmpty || rest.startsWith(' ') ? rest.trim() : null;
}
