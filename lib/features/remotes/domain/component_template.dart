import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

/// What a palette entry adds: a type, with optional labels and size
/// overriding the spec defaults (null = spec default).
typedef ComponentTemplate = ({
  ComponentType type,
  List<Label>? labels,
  int? w,
  int? h,
});
