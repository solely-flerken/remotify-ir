import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in the browser. Failures are only logged in debug builds.
Future<void> openExternalUrl(Uri uri) async {
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && kDebugMode) debugPrint('openExternalUrl: no app for $uri');
  } on Exception catch (e) {
    if (kDebugMode) debugPrint('openExternalUrl: $e');
  }
}
