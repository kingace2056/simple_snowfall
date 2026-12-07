import 'dart:math';
import 'dart:ui';

import '../enums/interaction_mode.dart';
import '../enums/snowfall_start_position.dart';
import '../models/snowfall_config.dart';
import '../models/snowflake.dart';

/// Pure delta-time particle physics engine for snowfall and seasonal particles.
///
/// Designed for zero per-frame allocations: particles are pooled and mutated
/// in place on each [step] call.
class SnowfallSimulation {
  static const int _accumulationBucketCount = 48;
  static const double _maxDeltaTime = 0.05;
  static const double _wrapMargin = 16.0;

  final Random _random;
  SnowfallConfig _config;
  Size _viewportSize = Size.zero;

  final List<Snowflake> _particles = [];
  final List<double> _accumulationBuckets =
      List<double>.filled(_accumulationBucketCount, 0.0);

  double _elapsedTime = 0.0;
  double _manualGustX = 0.0;
  Offset? _pointerPosition;

  /// Creates a simulation with the given [config] and optional [random] seed.
  SnowfallSimulation({
    required SnowfallConfig config,
    Random? random,
  })  : _config = config,
        _random = random ?? Random();

  /// Active simulation configuration.
  SnowfallConfig get config => _config;

  /// Current simulation time in seconds (used for twinkle and wave phases).
  double get elapsedTime => _elapsedTime;

  /// Current viewport size in logical pixels.
  Size get viewportSize => _viewportSize;

  /// Read-only view of all active particles (persistent + burst).
  List<Snowflake> get particles => _particles;

  /// Height values along the bottom edge for snowdrift rendering.
  List<double> get accumulationBuckets => _accumulationBuckets;

  /// Updates the active configuration and adjusts the particle pool size.
  void updateConfig(SnowfallConfig newConfig) {
    final oldCount = _config.numberOfSnowflakes;
    final oldColors = _config.colors;
    _config = newConfig;

    if (!_config.accumulation.enabled) {
      clearAccumulation();
    }

    if (_viewportSize.isEmpty) return;

    if (newConfig.numberOfSnowflakes != oldCount) {
      _syncPersistentPoolSize(newConfig.numberOfSnowflakes);
    }

    if (oldColors != newConfig.colors && newConfig.colors.isNotEmpty) {
      for (final p in _particles) {
        p.color = newConfig.colors[_random.nextInt(newConfig.colors.length)];
      }
    }
  }

  /// Sets or updates the viewport size, initializing particles on first layout.
  void updateViewportSize(Size size) {
    if (size.isEmpty || size == _viewportSize) return;
    final wasEmpty = _viewportSize.isEmpty;
    _viewportSize = size;

    if (wasEmpty) {
      _syncPersistentPoolSize(_config.numberOfSnowflakes);
    } else {
      // Keep particles inside the new bounds smoothly.
      for (final p in _particles) {
        p.x = p.x.clamp(0.0, size.width);
        p.y = p.y.clamp(0.0, size.height);
      }
    }
  }

  /// Sets the current pointer/touch position for interactive wind effects.
  void setPointerPosition(Offset? position) {
    _pointerPosition = position;
  }

  /// Triggers a temporary horizontal wind gust that decays smoothly.
  void triggerGust(double strengthX) {
    _manualGustX += strengthX;
  }

  /// Spawns a radial burst of temporary particles at [origin].
  void burst(Offset origin, {int count = 24}) {
    if (_viewportSize.isEmpty || count <= 0) return;

    for (var i = 0; i < count; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed = 90.0 + _random.nextDouble() * 190.0;
      final flake = _createFlake(
        x: origin.dx,
        y: origin.dy,
        isBurst: true,
      );
      flake.vx = cos(angle) * speed;
      flake.vy = sin(angle) * speed - 40.0;
      _particles.add(flake);
    }
  }

  /// Clears any accumulated snowdrift along the bottom edge.
  void clearAccumulation() {
    _accumulationBuckets.fillRange(0, _accumulationBuckets.length, 0.0);
  }

  /// Advances the physics simulation by [dtSeconds].
  void step(double dtSeconds) {
    if (_viewportSize.isEmpty || dtSeconds <= 0) return;

    final dt = dtSeconds > _maxDeltaTime ? _maxDeltaTime : dtSeconds;
    _elapsedTime += dt;

    final width = _viewportSize.width;
    final height = _viewportSize.height;
    final wind = _config.wind;

    // Smooth periodic gust + decaying manual gust.
    final gustWave = sin(2 * pi * wind.gustFrequency * _elapsedTime);
    final gustX = gustWave > 0 ? gustWave * wind.gustStrength : 0.0;
    final totalWindX = wind.baseX + gustX + _manualGustX;
    _manualGustX *= exp(-1.6 * dt);
    if (_manualGustX.abs() < 0.05) _manualGustX = 0.0;

    final interaction = _config.interaction;
    final pointer =
        interaction.mode == InteractionMode.none ? null : _pointerPosition;
    final interactionRadiusSq = interaction.radius * interaction.radius;
    final impulseDamping = exp(-3.5 * dt);

    final accConfig = _config.accumulation;
    if (accConfig.enabled && accConfig.meltRate > 0) {
      final melt = accConfig.meltRate * dt;
      for (var i = 0; i < _accumulationBuckets.length; i++) {
        if (_accumulationBuckets[i] > 0) {
          _accumulationBuckets[i] = max(0.0, _accumulationBuckets[i] - melt);
        }
      }
    }

    // Iterate backwards so burst particles can be removed in O(1) swap-remove.
    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      final parallax = _config.enableParallax ? (0.4 + 0.6 * p.depth) : 1.0;

      // Pointer repulsion or vortex swirl.
      if (pointer != null) {
        final dx = p.x - pointer.dx;
        final dy = p.y - pointer.dy;
        final distSq = dx * dx + dy * dy;
        if (distSq > 0.0001 && distSq < interactionRadiusSq) {
          final dist = sqrt(distSq);
          final falloff = 1.0 - (dist / interaction.radius);
          final force = interaction.strength * falloff * dt;
          final nx = dx / dist;
          final ny = dy / dist;

          if (interaction.mode == InteractionMode.repel) {
            p.vx += nx * force;
            p.vy += ny * force;
          } else if (interaction.mode == InteractionMode.vortex) {
            // Tangential swirl + slight outward push.
            p.vx += (-ny * 1.15 + nx * 0.25) * force;
            p.vy += (nx * 1.15 + ny * 0.25) * force;
          }
        }
      }

      // Base gravity, wind, and sinusoidal sway.
      final sway = sin(_elapsedTime * 1.8 + p.phase) * wind.turbulence;
      final stepVx = (totalWindX + sway) * parallax + p.vx;
      final stepVy = (_config.gravity + wind.baseY) * parallax + p.vy;

      p.x += stepVx * dt;
      p.y += stepVy * dt;
      p.rotation += p.angularVelocity * dt;

      // Dampen transient impulse velocity.
      p.vx *= impulseDamping;
      p.vy *= impulseDamping;

      // Wrap horizontally.
      if (p.x < -_wrapMargin) {
        p.x = width + _wrapMargin;
      } else if (p.x > width + _wrapMargin) {
        p.x = -_wrapMargin;
      }

      // Check snowdrift landing or bottom exit.
      final landingY = accConfig.enabled
          ? height - _sampleAccumulationAt(p.x, width)
          : height + _wrapMargin;

      if (p.y >= landingY) {
        if (accConfig.enabled) {
          _depositSnow(p.x, width, p.effectiveRadius(_config.enableParallax));
        }

        if (p.isBurst) {
          _removeBurstAt(i);
        } else {
          _respawnAtTop(p, width);
        }
      } else if (p.y < -_wrapMargin * 3 && p.isBurst) {
        _removeBurstAt(i);
      }
    }
  }

  void _removeBurstAt(int index) {
    final last = _particles.removeLast();
    if (index < _particles.length) {
      _particles[index] = last;
    }
  }

  void _syncPersistentPoolSize(int targetCount) {
    var persistentCount = 0;
    for (final p in _particles) {
      if (!p.isBurst) persistentCount++;
    }

    if (persistentCount < targetCount) {
      final toAdd = targetCount - persistentCount;
      for (var i = 0; i < toAdd; i++) {
        _particles.add(_spawnInitialFlake());
      }
    } else if (persistentCount > targetCount) {
      var toRemove = persistentCount - targetCount;
      for (var i = _particles.length - 1; i >= 0 && toRemove > 0; i--) {
        if (!_particles[i].isBurst) {
          _removeBurstAt(i);
          toRemove--;
        }
      }
    }
  }

  Snowflake _spawnInitialFlake() {
    final w = _viewportSize.width;
    final h = _viewportSize.height;

    final (double x, double y) = switch (_config.startPosition) {
      SnowfallStartPosition.top => (_random.nextDouble() * w, -_random.nextDouble() * 20),
      SnowfallStartPosition.left => (0.0, _random.nextDouble() * h),
      SnowfallStartPosition.right => (w, _random.nextDouble() * h),
      SnowfallStartPosition.bottom => (_random.nextDouble() * w, h),
      SnowfallStartPosition.center => (
          w * 0.5 + (_random.nextDouble() - 0.5) * 40,
          h * 0.5 + (_random.nextDouble() - 0.5) * 40,
        ),
      SnowfallStartPosition.random => (
          _random.nextDouble() * w,
          _random.nextDouble() * h,
        ),
    };

    return _createFlake(x: x, y: y);
  }

  Snowflake _createFlake({
    required double x,
    required double y,
    bool isBurst = false,
  }) {
    final depth = 0.25 + _random.nextDouble() * 0.75;
    final radius = _config.minRadius +
        _random.nextDouble() * (_config.maxRadius - _config.minRadius);
    final colors = _config.colors;
    final color = colors.isEmpty
        ? const Color(0xFFFFFFFF)
        : colors[_random.nextInt(colors.length)];

    return Snowflake(
      x: x,
      y: y,
      radius: radius,
      depth: depth,
      phase: _random.nextDouble() * 2 * pi,
      rotation: _random.nextDouble() * 2 * pi,
      angularVelocity: (_random.nextDouble() - 0.5) * 2.4,
      opacity: _config.enableParallax ? (0.35 + 0.65 * depth) : 0.9,
      color: color,
      isBurst: isBurst,
    );
  }

  void _respawnAtTop(Snowflake p, double width) {
    p.x = _random.nextDouble() * width;
    p.y = -_wrapMargin - _random.nextDouble() * 12.0;
    p.vx = 0.0;
    p.vy = 0.0;
    p.depth = 0.25 + _random.nextDouble() * 0.75;
    p.radius = _config.minRadius +
        _random.nextDouble() * (_config.maxRadius - _config.minRadius);
    p.opacity = _config.enableParallax ? (0.35 + 0.65 * p.depth) : 0.9;
    final colors = _config.colors;
    if (colors.isNotEmpty) {
      p.color = colors[_random.nextInt(colors.length)];
    }
  }

  double _sampleAccumulationAt(double x, double width) {
    if (width <= 0) return 0.0;
    final norm = (x / width).clamp(0.0, 0.9999);
    final idx = (norm * _accumulationBucketCount).floor();
    return _accumulationBuckets[idx];
  }

  void _depositSnow(double x, double width, double radius) {
    if (width <= 0) return;
    final norm = (x / width).clamp(0.0, 0.9999);
    final idx = (norm * _accumulationBucketCount).floor();
    final acc = _config.accumulation;
    final delta = acc.growthRate * (radius * 0.35);

    _accumulationBuckets[idx] =
        min(acc.maxHeight, _accumulationBuckets[idx] + delta);

    // Smooth neighbor buckets slightly for organic snowdrift curves.
    if (idx > 0) {
      _accumulationBuckets[idx - 1] =
          min(acc.maxHeight, _accumulationBuckets[idx - 1] + delta * 0.35);
    }
    if (idx < _accumulationBucketCount - 1) {
      _accumulationBuckets[idx + 1] =
          min(acc.maxHeight, _accumulationBuckets[idx + 1] + delta * 0.35);
    }
  }
}
