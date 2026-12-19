/// IR carrier frequency in Hz. Fixed for all remotes and never stored.
const int irCarrierHz = 38000;

/// Use the simulated Receiver and IR Blaster (`--dart-define=FAKE_HARDWARE=true`).
const bool fakeHardware = bool.fromEnvironment('FAKE_HARDWARE');
