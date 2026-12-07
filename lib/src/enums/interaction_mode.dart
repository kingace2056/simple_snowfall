/// How pointer or touch input affects nearby particles.
enum InteractionMode {
  /// Ignore pointer events (zero hit-test overhead).
  none,

  /// Push particles radially away from the pointer.
  repel,

  /// Swirl particles in a vortex around the pointer.
  vortex,
}
