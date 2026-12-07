import 'dart:ui';

import '../enums/particle_shape.dart';
import '../enums/snowfall_start_position.dart';
import 'accumulation_config.dart';
import 'interaction_config.dart';
import 'wind_config.dart';

/// Complete configuration for a snowfall or particle simulation.
class SnowfallConfig {
  /// Number of persistent particles maintained in the pool.
  final int numberOfSnowflakes;

  /// Base downward fall speed in logical pixels per second.
  final double gravity;

  /// Minimum particle radius in logical pixels.
  final double minRadius;

  /// Maximum particle radius in logical pixels.
  final double maxRadius;

  /// Palette of colors randomly assigned to particles.
  final List<Color> colors;

  /// Visual shape used to render particles.
  final ParticleShape shape;

  /// Initial spawn distribution when the simulation starts.
  final SnowfallStartPosition startPosition;

  /// Wind, gusts, and horizontal turbulence settings.
  final WindConfig wind;

  /// Pointer / touch interaction settings.
  final InteractionConfig interaction;

  /// Bottom-edge snowdrift accumulation settings.
  final AccumulationConfig accumulation;

  /// Scales particle size, speed, and opacity by depth (0.25..1.0) for 3D parallax.
  final bool enableParallax;

  /// Subtle sinusoidal opacity shimmer for each particle.
  final bool enableTwinkle;

  /// Creates a snowfall configuration.
  const SnowfallConfig({
    this.numberOfSnowflakes = 120,
    this.gravity = 65.0,
    this.minRadius = 1.8,
    this.maxRadius = 4.5,
    this.colors = const [Color(0xFFFFFFFF)],
    this.shape = ParticleShape.circle,
    this.startPosition = SnowfallStartPosition.random,
    this.wind = const WindConfig(),
    this.interaction = const InteractionConfig(),
    this.accumulation = const AccumulationConfig(),
    this.enableParallax = true,
    this.enableTwinkle = false,
  })  : assert(numberOfSnowflakes >= 0),
        assert(minRadius > 0),
        assert(maxRadius >= minRadius);

  /// Returns a copy with the specified fields overridden.
  SnowfallConfig copyWith({
    int? numberOfSnowflakes,
    double? gravity,
    double? minRadius,
    double? maxRadius,
    List<Color>? colors,
    ParticleShape? shape,
    SnowfallStartPosition? startPosition,
    WindConfig? wind,
    InteractionConfig? interaction,
    AccumulationConfig? accumulation,
    bool? enableParallax,
    bool? enableTwinkle,
  }) {
    return SnowfallConfig(
      numberOfSnowflakes: numberOfSnowflakes ?? this.numberOfSnowflakes,
      gravity: gravity ?? this.gravity,
      minRadius: minRadius ?? this.minRadius,
      maxRadius: maxRadius ?? this.maxRadius,
      colors: colors ?? this.colors,
      shape: shape ?? this.shape,
      startPosition: startPosition ?? this.startPosition,
      wind: wind ?? this.wind,
      interaction: interaction ?? this.interaction,
      accumulation: accumulation ?? this.accumulation,
      enableParallax: enableParallax ?? this.enableParallax,
      enableTwinkle: enableTwinkle ?? this.enableTwinkle,
    );
  }
}
