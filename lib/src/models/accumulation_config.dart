import 'dart:ui';

/// Configuration for optional snowdrift accumulation along the bottom edge.
class AccumulationConfig {
  /// Whether snowflakes pile up along the bottom edge.
  final bool enabled;

  /// Maximum snowdrift height in logical pixels.
  final double maxHeight;

  /// Height added per landed flake (scaled by flake radius).
  final double growthRate;

  /// Continuous melt rate in logical pixels per second.
  final double meltRate;

  /// Fill color for the accumulated snowdrift.
  final Color color;

  /// Creates an accumulation configuration.
  const AccumulationConfig({
    this.enabled = false,
    this.maxHeight = 48.0,
    this.growthRate = 0.65,
    this.meltRate = 0.4,
    this.color = const Color(0xE6FFFFFF),
  });

  /// Returns a copy with the specified fields overridden.
  AccumulationConfig copyWith({
    bool? enabled,
    double? maxHeight,
    double? growthRate,
    double? meltRate,
    Color? color,
  }) {
    return AccumulationConfig(
      enabled: enabled ?? this.enabled,
      maxHeight: maxHeight ?? this.maxHeight,
      growthRate: growthRate ?? this.growthRate,
      meltRate: meltRate ?? this.meltRate,
      color: color ?? this.color,
    );
  }
}
