/// The deployed Worker's URL, without a trailing slash.
const String gatewayBaseUrl =
    'https://remotify-gateway.dev-playset799.workers.dev';

/// The Cloud project number linked for Play Integrity.
const int playCloudProjectNumber = 227291562428;

const bool gatewayConfigured =
    gatewayBaseUrl != '' && playCloudProjectNumber != 0;

const String gatewayMessagesUrl = '$gatewayBaseUrl/v1/messages';

/// Mirrors FREE_MONTHLY_LIMIT in `gateway/src/config.ts`.
const int freeQuotaMonthlyLimit = 20;

const String gatewayDeviceIdHeader = 'x-device-id';
const String gatewayIntegrityTokenHeader = 'x-integrity-token';

const String gatewayQuotaLimitHeader = 'x-free-generations-limit';
const String gatewayQuotaLeftHeader = 'x-free-generations-left';
const String gatewayQuotaResetHeader = 'x-free-generations-reset';
