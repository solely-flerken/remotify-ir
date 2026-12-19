import 'package:uuid/uuid.dart';

/// Returns a fresh random (v4) UUID string for use as an entity id.
String newId() => const Uuid().v4();
