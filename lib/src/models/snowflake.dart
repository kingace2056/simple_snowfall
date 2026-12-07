import 'dart:ui';

/// Mutable state for a single particle in [SnowfallSimulation].
///
/// Reused across its lifetime to avoid per-frame object allocations.
class Snowflake {
  /// Current horizontal position in logical pixels.
  double x;

  /// Current vertical position in logical pixels.
  double y;

  /// Additional horizontal impulse velocity (e.g. from pointer interaction or bursts).
  double vx;

  /// Additional vertical impulse velocity (e.g. from pointer interaction or bursts).
  double vy;

  /// Base particle radius before parallax scaling.
  double radius;

  /// Depth factor in `[0.25, 1.0]` used for parallax speed, size, and opacity.
  double depth;

  /// Phase offset in `[0, 2*pi]` for independent sinusoidal sway and twinkle.
  double phase;

  /// Current rotation angle in radians (used by crystals, petals, and confetti).
  double rotation;

  /// Rotation speed in radians per second.
  double angularVelocity;

  /// Base opacity in `(0.0, 1.0]`.
  double opacity;

  /// Particle color.
  Color color;

  /// Whether this particle was spawned via `burst()` and should be removed on exit.
  bool isBurst;

  /// Creates a particle state object.
  Snowflake({
    required this.x,
    required this.y,
    this.vx = 0.0,
    this.vy = 0.0,
    required this.radius,
    required this.depth,
    required this.phase,
    this.rotation = 0.0,
    this.angularVelocity = 0.0,
    required this.opacity,
    required this.color,
    this.isBurst = false,
  });

  /// Effective radius accounting for [depth] when parallax is enabled.
  double effectiveRadius(bool enableParallax) =>
      enableParallax ? radius * (0.45 + 0.55 * depth) : radius;
}
