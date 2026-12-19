import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/generation/data/anthropic_remote_generator.dart';
import 'package:remotify_ir/features/generation/domain/remote_generator.dart';

final remoteGeneratorProvider = Provider<RemoteGenerator>((ref) {
  final generator = AnthropicRemoteGenerator();
  ref.onDispose(generator.dispose);
  return generator;
});
