/// Wind and atmospheric turbulence parameters for [SnowfallSimulation].
class WindConfig {
  /// Constant horizontal wind speed in logical pixels per second.
  /// Positive values blow right; negative values blow left.
  final double baseX;

  /// Constant vertical wind offset in logical pixels per second.
  final double baseY;

  /// Peak additional wind speed during periodic gusts (pixels/sec).
  final double gustStrength;

  /// Frequency of wind gusts in cycles per second (Hz).
  final double gustFrequency;

  /// Amplitude of per-flake sinusoidal horizontal sway (pixels/sec).
  final double turbulence;

  /// Creates a wind configuration.
  const WindConfig({
    this.baseX = 12.0,
    this.baseY = 0.0,
    this.gustStrength = 25.0,
    this.gustFrequency = 0.15,
    this.turbulence = 18.0,
  });

  /// Returns a copy with the specified fields overridden.
  WindConfig copyWith({
    double? baseX,
    double? baseY,
    double? gustStrength,
    double? gustFrequency,
    double? turbulence,
  }) {
    return WindConfig(
      baseX: baseX ?? this.baseX,
      baseY: baseY ?? this.baseY,
      gustStrength: gustStrength ?? this.gustStrength,
      gustFrequency: gustFrequency ?? this.gustFrequency,
      turbulence: turbulence ?? this.turbulence,
    );
  }
}
