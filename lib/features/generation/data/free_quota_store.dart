import 'package:remotify_ir/features/generation/domain/free_quota.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _quotaKey = 'generation.freeQuota';

/// The last reported Free Quota, persisted in shared preferences.
class FreeQuotaStore {
  FreeQuotaStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<FreeQuotaStore> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_quotaKey},
      ),
    );
    return FreeQuotaStore(prefs);
  }

  FreeQuota? load() => switch (_prefs.getStringList(_quotaKey)) {
    [final limit, final left, final resetsAt] => FreeQuota.tryParse(
      limit,
      left,
      resetsAt,
    ),
    _ => null,
  };

  // One entry, so the three values can't get out of step.
  Future<void> save(FreeQuota quota) => _prefs.setStringList(_quotaKey, [
    '${quota.limit}',
    '${quota.left}',
    quota.resetsAt.toIso8601String(),
  ]);
}
