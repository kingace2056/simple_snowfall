import 'dart:ui';

import '../enums/interaction_mode.dart';
import '../enums/particle_shape.dart';
import 'accumulation_config.dart';
import 'interaction_config.dart';
import 'snowfall_config.dart';
import 'wind_config.dart';

/// Curated presets for instant seasonal and atmospheric particle effects.
abstract final class SnowfallPreset {
  /// Calm, cozy winter snowfall with soft circles and gentle sway.
  static const SnowfallConfig gentle = SnowfallConfig(
    numberOfSnowflakes: 120,
    gravity: 55.0,
    minRadius: 1.8,
    maxRadius: 4.5,
    shape: ParticleShape.circle,
    wind: WindConfig(
      baseX: 10.0,
      gustStrength: 18.0,
      gustFrequency: 0.12,
      turbulence: 20.0,
    ),
    interaction: InteractionConfig(mode: InteractionMode.repel),
    enableParallax: true,
  );

  /// Fast, windy snowstorm with velocity streaks and snowdrift buildup.
  static const SnowfallConfig blizzard = SnowfallConfig(
    numberOfSnowflakes: 260,
    gravity: 195.0,
    minRadius: 1.5,
    maxRadius: 4.0,
    shape: ParticleShape.streak,
    wind: WindConfig(
      baseX: 145.0,
      gustStrength: 95.0,
      gustFrequency: 0.35,
      turbulence: 35.0,
    ),
    interaction: InteractionConfig(mode: InteractionMode.vortex, radius: 130.0),
    accumulation: AccumulationConfig(enabled: true, maxHeight: 52.0),
    enableParallax: true,
  );

  /// Dreamy glowing bokeh particles with twinkling opacity.
  static const SnowfallConfig twilightBokeh = SnowfallConfig(
    numberOfSnowflakes: 70,
    gravity: 38.0,
    minRadius: 5.0,
    maxRadius: 13.0,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFB3E5FC),
      Color(0xFFE1F5FE),
    ],
    shape: ParticleShape.bokeh,
    wind: WindConfig(
      baseX: 6.0,
      gustStrength: 14.0,
      gustFrequency: 0.1,
      turbulence: 16.0,
    ),
    interaction: InteractionConfig(mode: InteractionMode.repel),
    enableParallax: true,
    enableTwinkle: true,
  );

  /// Crystalline 6-point snowflakes with crisp winter shimmer.
  static const SnowfallConfig crystalFrost = SnowfallConfig(
    numberOfSnowflakes: 85,
    gravity: 48.0,
    minRadius: 4.0,
    maxRadius: 9.0,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFE0F7FA),
    ],
    shape: ParticleShape.crystal,
    wind: WindConfig(
      baseX: 14.0,
      gustStrength: 22.0,
      gustFrequency: 0.15,
      turbulence: 24.0,
    ),
    interaction: InteractionConfig(mode: InteractionMode.repel),
    enableParallax: true,
    enableTwinkle: true,
  );

  /// Floating spring cherry blossom petals.
  static const SnowfallConfig cherryBlossom = SnowfallConfig(
    numberOfSnowflakes: 80,
    gravity: 52.0,
    minRadius: 4.0,
    maxRadius: 7.5,
    colors: [
      Color(0xFFFFB7C5),
      Color(0xFFFFD1DC),
      Color(0xFFFFF0F5),
    ],
    shape: ParticleShape.petal,
    wind: WindConfig(
      baseX: 28.0,
      gustStrength: 35.0,
      gustFrequency: 0.2,
      turbulence: 32.0,
    ),
    interaction: InteractionConfig(mode: InteractionMode.vortex),
    enableParallax: true,
  );

  /// Festive multi-color confetti celebration.
  static const SnowfallConfig confetti = SnowfallConfig(
    numberOfSnowflakes: 130,
    gravity: 115.0,
    minRadius: 3.5,
    maxRadius: 6.5,
    colors: [
      Color(0xFFFF5252),
      Color(0xFFFFD740),
      Color(0xFF69F0AE),
      Color(0xFF40C4FF),
      Color(0xFFE040FB),
    ],
    shape: ParticleShape.confetti,
    wind: WindConfig(
      baseX: 15.0,
      gustStrength: 30.0,
      gustFrequency: 0.25,
      turbulence: 40.0,
    ),
    interaction: InteractionConfig(mode: InteractionMode.repel),
    enableParallax: true,
  );
}
