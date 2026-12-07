import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../controller/snowfall_controller.dart';
import '../enums/particle_shape.dart';
import 'particle_atlas.dart';

/// High-performance [CustomPainter] that batches all particles into a single
/// GPU [Canvas.drawRawAtlas] call using zero-copy typed-data views.
class SnowPainter extends CustomPainter {
  static const double _atlasBaseRadius = 22.0;

  final SnowfallController controller;
  final ParticleAtlas atlas;

  final Paint _atlasPaint = Paint()..filterQuality = FilterQuality.low;
  final Paint _accumulationPaint = Paint()..style = PaintingStyle.fill;

  int _capacity = 0;
  Float32List _rstTransforms = Float32List(0);
  Float32List _rects = Float32List(0);
  Int32List _colors = Int32List(0);

  /// Creates a batched painter listening to [controller] with [atlas].
  SnowPainter(this.controller, this.atlas) : super(repaint: controller);

  void _ensureCapacity(int count) {
    if (count <= _capacity) return;
    _capacity = max(count, _capacity == 0 ? 128 : _capacity * 2);
    _rstTransforms = Float32List(_capacity * 4);
    _rects = Float32List(_capacity * 4);
    _colors = Int32List(_capacity);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sim = controller.simulation;
    final particles = sim.particles;
    final count = particles.length;

    if (count > 0) {
      _ensureCapacity(count);

      final config = sim.config;
      final shape = config.shape;
      final enableParallax = config.enableParallax;
      final enableTwinkle = config.enableTwinkle;
      final elapsed = sim.elapsedTime;
      final (rectL, rectT, rectR, rectB) = ParticleAtlas.rectFor(shape);
      final isSymmetric =
          shape == ParticleShape.circle || shape == ParticleShape.bokeh;
      final isStreak = shape == ParticleShape.streak;
      final baseWindX = config.wind.baseX;
      final gravity = config.gravity;

      for (var i = 0; i < count; i++) {
        final p = particles[i];
        final radius = p.effectiveRadius(enableParallax);
        final scale = radius / _atlasBaseRadius;

        double scos;
        double ssin;
        if (isSymmetric) {
          scos = scale;
          ssin = 0.0;
        } else {
          final angle = isStreak
              ? atan2(
                  gravity * (enableParallax ? (0.4 + 0.6 * p.depth) : 1.0) +
                      p.vy,
                  baseWindX * (enableParallax ? (0.4 + 0.6 * p.depth) : 1.0) +
                      p.vx,
                )
              : p.rotation;
          scos = scale * cos(angle);
          ssin = scale * sin(angle);
        }

        const anchor = ParticleAtlas.cellHalf;
        final tx = p.x - (scos * anchor - ssin * anchor);
        final ty = p.y - (ssin * anchor + scos * anchor);

        final tIdx = i * 4;
        _rstTransforms[tIdx] = scos;
        _rstTransforms[tIdx + 1] = ssin;
        _rstTransforms[tIdx + 2] = tx;
        _rstTransforms[tIdx + 3] = ty;

        _rects[tIdx] = rectL;
        _rects[tIdx + 1] = rectT;
        _rects[tIdx + 2] = rectR;
        _rects[tIdx + 3] = rectB;

        var alpha = p.opacity;
        if (enableTwinkle) {
          final twinkle = 0.65 + 0.35 * sin(elapsed * 3.2 + p.phase);
          alpha = (alpha * twinkle).clamp(0.08, 1.0);
        }
        final aByte = (alpha * 255.0).round().clamp(0, 255);
        _colors[i] = (aByte << 24) | (p.color.toARGB32() & 0x00FFFFFF);
      }

      canvas.drawRawAtlas(
        atlas.image,
        Float32List.sublistView(_rstTransforms, 0, count * 4),
        Float32List.sublistView(_rects, 0, count * 4),
        Int32List.sublistView(_colors, 0, count),
        BlendMode.modulate,
        Offset.zero & size,
        _atlasPaint,
      );
    }

    if (sim.config.accumulation.enabled) {
      _paintAccumulation(
        canvas,
        size,
        sim.accumulationBuckets,
        sim.config.accumulation.color,
      );
    }
  }

  void _paintAccumulation(
    Canvas canvas,
    Size size,
    List<double> buckets,
    Color color,
  ) {
    if (buckets.isEmpty) return;
    var hasSnow = false;
    for (final h in buckets) {
      if (h > 0.2) {
        hasSnow = true;
        break;
      }
    }
    if (!hasSnow) return;

    final path = Path()..moveTo(0, size.height);
    final stepX = size.width / (buckets.length - 1);

    path.lineTo(0, size.height - buckets[0]);
    for (var i = 0; i < buckets.length - 1; i++) {
      final x1 = i * stepX;
      final y1 = size.height - buckets[i];
      final x2 = (i + 1) * stepX;
      final y2 = size.height - buckets[i + 1];
      final midX = (x1 + x2) * 0.5;
      final midY = (y1 + y2) * 0.5;
      path.quadraticBezierTo(x1, y1, midX, midY);
    }
    path.lineTo(size.width, size.height - buckets.last);
    path.lineTo(size.width, size.height);
    path.close();

    _accumulationPaint.color = color;
    canvas.drawPath(path, _accumulationPaint);
  }

  @override
  bool shouldRepaint(covariant SnowPainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.atlas != atlas;
}
