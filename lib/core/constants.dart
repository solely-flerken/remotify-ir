/// IR carrier frequency in Hz. Fixed for all remotes and never stored.
const int irCarrierHz = 38000;

/// Use the simulated Receiver and IR Blaster (`--dart-define=FAKE_HARDWARE=true`).
const bool fakeHardware = bool.fromEnvironment('FAKE_HARDWARE');

/// Remote canvas width in cells; also passed to the AI prompt.
const int gridColumns = 6;

/// Interval between repeated sends while a button is held.
const Duration irRepeatInterval = Duration(milliseconds: 110);

/// Minimum entries for a valid IR pattern (drops NEC repeat frames and noise).
const int minPatternEntries = 10;

/// Valid patterns within this window after an accepted one are ignored (held button).
const Duration captureDebounce = Duration(milliseconds: 300);

/// Per-entry relative tolerance for pattern matching (±25 %).
const double patternMatchTolerance = 0.25;
