import 'dart:math';

import 'package:flutter/widgets.dart';

import '../enums/particle_shape.dart';
import '../models/snowflake.dart';
import '../models/snowfall_config.dart';

/// Stateless, allocation-free particle shape renderer.
class ParticleRenderer {
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  /// Draws a single [particle] onto [canvas] according to [config].
  void drawParticle({
    required Canvas canvas,
    required Snowflake particle,
    required SnowfallConfig config,
    required double elapsedTime,
  }) {
    final radius = particle.effectiveRadius(config.enableParallax);
    var alpha = particle.opacity;

    if (config.enableTwinkle) {
      final twinkle = 0.65 + 0.35 * sin(elapsedTime * 3.2 + particle.phase);
      alpha = (alpha * twinkle).clamp(0.08, 1.0);
    }

    final color = particle.color.withValues(alpha: alpha);

    switch (config.shape) {
      case ParticleShape.circle:
        _fillPaint.color = color;
        canvas.drawCircle(Offset(particle.x, particle.y), radius, _fillPaint);

      case ParticleShape.bokeh:
        // Layered concentric circles emulate soft bokeh without expensive blur shaders.
        _fillPaint.color = particle.color.withValues(alpha: alpha * 0.18);
        canvas.drawCircle(
          Offset(particle.x, particle.y),
          radius * 1.85,
          _fillPaint,
        );
        _fillPaint.color = particle.color.withValues(alpha: alpha * 0.35);
        canvas.drawCircle(
          Offset(particle.x, particle.y),
          radius * 1.25,
          _fillPaint,
        );
        _fillPaint.color = particle.color.withValues(alpha: alpha * 0.85);
        canvas.drawCircle(
          Offset(particle.x, particle.y),
          radius * 0.65,
          _fillPaint,
        );

      case ParticleShape.crystal:
        _drawCrystal(canvas, particle, radius, color);

      case ParticleShape.streak:
        _drawStreak(canvas, particle, radius, color, config);

      case ParticleShape.confetti:
        _drawConfetti(canvas, particle, radius, color);

      case ParticleShape.petal:
        _drawPetal(canvas, particle, radius, color);
    }
  }

  void _drawCrystal(
    Canvas canvas,
    Snowflake p,
    double radius,
    Color color,
  ) {
    _strokePaint
      ..color = color
      ..strokeWidth = (radius * 0.22).clamp(0.8, 2.0);

    canvas.save();
    canvas.translate(p.x, p.y);
    canvas.rotate(p.rotation);

    const arms = 6;
    const step = pi / 3;
    for (var i = 0; i < arms; i++) {
      final angle = i * step;
      final cosA = cos(angle);
      final sinA = sin(angle);
      canvas.drawLine(
        Offset.zero,
        Offset(cosA * radius, sinA * radius),
        _strokePaint,
      );

      // Small V-branch near tip of each arm.
      final bx = cosA * radius * 0.6;
      final by = sinA * radius * 0.6;
      final branchLen = radius * 0.32;
      canvas.drawLine(
        Offset(bx, by),
        Offset(
          bx + cos(angle + 0.6) * branchLen,
          by + sin(angle + 0.6) * branchLen,
        ),
        _strokePaint,
      );
      canvas.drawLine(
        Offset(bx, by),
        Offset(
          bx + cos(angle - 0.6) * branchLen,
          by + sin(angle - 0.6) * branchLen,
        ),
        _strokePaint,
      );
    }
    canvas.restore();
  }

  void _drawStreak(
    Canvas canvas,
    Snowflake p,
    double radius,
    Color color,
    SnowfallConfig config,
  ) {
    final parallax = config.enableParallax ? (0.4 + 0.6 * p.depth) : 1.0;
    final vx = config.wind.baseX * parallax + p.vx;
    final vy = config.gravity * parallax + p.vy;
    final speed = sqrt(vx * vx + vy * vy).clamp(1.0, 600.0);
    final length = (radius * 2.2 + speed * 0.04).clamp(4.0, 26.0);
    final nx = vx / speed;
    final ny = vy / speed;

    _strokePaint
      ..color = color
      ..strokeWidth = (radius * 0.75).clamp(1.0, 3.2);

    canvas.drawLine(
      Offset(p.x - nx * length * 0.5, p.y - ny * length * 0.5),
      Offset(p.x + nx * length * 0.5, p.y + ny * length * 0.5),
      _strokePaint,
    );
  }

  void _drawConfetti(
    Canvas canvas,
    Snowflake p,
    double radius,
    Color color,
  ) {
    _fillPaint.color = color;
    canvas.save();
    canvas.translate(p.x, p.y);
    canvas.rotate(p.rotation);
    final tiltScale = (0.35 + 0.65 * cos(p.rotation * 2.0).abs());
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 2.1,
          height: radius * 1.15 * tiltScale,
        ),
        const Radius.circular(1.2),
      ),
      _fillPaint,
    );
    canvas.restore();
  }

  void _drawPetal(
    Canvas canvas,
    Snowflake p,
    double radius,
    Color color,
  ) {
    _fillPaint.color = color;
    canvas.save();
    canvas.translate(p.x, p.y);
    canvas.rotate(p.rotation);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.0,
        height: radius * 1.1,
      ),
      _fillPaint,
    );
    canvas.restore();
  }
}
