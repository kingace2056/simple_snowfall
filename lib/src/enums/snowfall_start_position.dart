/// Initial spawn region for snowflakes when a simulation starts.
enum SnowfallStartPosition {
  /// Spawn along the top edge.
  top,

  /// Spawn along the left edge.
  left,

  /// Spawn along the right edge.
  right,

  /// Spawn along the bottom edge.
  bottom,

  /// Spawn near the center of the canvas.
  center,

  /// Distribute uniformly across the entire canvas.
  random,
}
