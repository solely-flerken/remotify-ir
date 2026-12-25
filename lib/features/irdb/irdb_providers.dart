import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/irdb/data/ir_database_json.dart';
import 'package:remotify_ir/features/irdb/domain/ir_database.dart';

/// The bundled IR database, loaded on first use and kept. A failure is final:
/// retrying can't fix a broken asset.
final irDatabaseProvider = FutureProvider<IrDatabase>((ref) async {
  final asset = await rootBundle.load('assets/ir_index.json');
  return compute(decodeIrDatabase, Uint8List.sublistView(asset));
}, retry: (_, _) => null);
