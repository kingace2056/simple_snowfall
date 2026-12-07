import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../models/snowfall_config.dart';
import '../physics/snowfall_simulation.dart';

/// Controls a [SnowfallWidget] at runtime without rebuilding the widget tree.
///
/// Acts as the [Listenable] passed to [CustomPainter] so only the canvas
/// repaints on each animation tick.
class SnowfallController extends ChangeNotifier {
  final SnowfallSimulation _simulation;
  bool _isPlaying;

  /// Creates a controller with an optional initial [config] and [autoPlay] state.
  SnowfallController({
    SnowfallConfig config = const SnowfallConfig(),
    bool autoPlay = true,
  })  : _simulation = SnowfallSimulation(config: config),
        _isPlaying = autoPlay;

  /// Underlying physics simulation.
  SnowfallSimulation get simulation => _simulation;

  /// Current configuration.
  SnowfallConfig get config => _simulation.config;

  /// Whether the simulation is actively advancing on ticks.
  bool get isPlaying => _isPlaying;

  /// Resumes the snowfall simulation.
  void play() {
    if (_isPlaying) return;
    _isPlaying = true;
    notifyListeners();
  }

  /// Pauses the snowfall simulation while preserving particle positions.
  void pause() {
    if (!_isPlaying) return;
    _isPlaying = false;
    notifyListeners();
  }

  /// Toggles between playing and paused states.
  void toggle() => _isPlaying ? pause() : play();

  /// Replaces the active configuration at runtime.
  void updateConfig(SnowfallConfig newConfig) {
    _simulation.updateConfig(newConfig);
    notifyListeners();
  }

  /// Updates the viewport size (called automatically by [SnowfallWidget]).
  void updateViewportSize(Size size) {
    _simulation.updateViewportSize(size);
  }

  /// Updates pointer coordinates for interactive wind/vortex effects.
  void setPointerPosition(Offset? position) {
    _simulation.setPointerPosition(position);
  }

  /// Spawns a radial burst of particles at [origin].
  void burst(Offset origin, {int count = 24}) {
    _simulation.burst(origin, count: count);
    notifyListeners();
  }

  /// Triggers a temporary horizontal wind gust (positive = right, negative = left).
  void triggerGust(double strengthX) {
    _simulation.triggerGust(strengthX);
    notifyListeners();
  }

  /// Clears any accumulated snowdrift along the bottom edge.
  void clearAccumulation() {
    _simulation.clearAccumulation();
    notifyListeners();
  }

  /// Advances the simulation by [dtSeconds] and notifies the painter to repaint.
  void tick(double dtSeconds) {
    if (!_isPlaying) return;
    _simulation.step(dtSeconds);
    notifyListeners();
  }
}
