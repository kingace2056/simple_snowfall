import '../enums/interaction_mode.dart';

/// Configuration for pointer / touch interaction with snowflakes.
class InteractionConfig {
  /// How pointer movement or drags affect nearby particles.
  final InteractionMode mode;

  /// Radius of influence around the pointer in logical pixels.
  final double radius;

  /// Force multiplier applied to particles inside [radius].
  final double strength;

  /// Creates an interaction configuration.
  const InteractionConfig({
    this.mode = InteractionMode.none,
    this.radius = 110.0,
    this.strength = 420.0,
  });

  /// Returns a copy with the specified fields overridden.
  InteractionConfig copyWith({
    InteractionMode? mode,
    double? radius,
    double? strength,
  }) {
    return InteractionConfig(
      mode: mode ?? this.mode,
      radius: radius ?? this.radius,
      strength: strength ?? this.strength,
    );
  }
}
