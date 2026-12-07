import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../enums/particle_shape.dart';

/// Pre-renders all [ParticleShape] variants into a single GPU-resident
/// [ui.Image] sprite sheet so [Canvas.drawRawAtlas] can render thousands of
/// particles in a single draw call.
class ParticleAtlas {
  /// Width and height of each square sprite cell in pixels.
  static const double cellSize = 64.0;

  /// Center anchor inside each [cellSize] x [cellSize] cell.
  static const double cellHalf = cellSize * 0.5;

  final ui.Image image;

  ParticleAtlas._(this.image);

  /// Generates the sprite sheet synchronously using [ui.Picture.toImageSync].
  static ParticleAtlas create() {
    final shapes = ParticleShape.values;
    final totalWidth = (shapes.length * cellSize).toInt();
    final totalHeight = cellSize.toInt();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, totalWidth.toDouble(), totalHeight.toDouble()),
    );

    for (var i = 0; i < shapes.length; i++) {
      final cx = i * cellSize + cellHalf;
      const cy = cellHalf;
      _drawShapeCell(canvas, shapes[i], cx, cy);
    }

    final picture = recorder.endRecording();
    final image = picture.toImageSync(totalWidth, totalHeight);
    picture.dispose();
    return ParticleAtlas._(image);
  }

  /// Returns the source [Rect] bounds `(left, top, right, bottom)` for [shape].
  static (double left, double top, double right, double bottom) rectFor(
    ParticleShape shape,
  ) {
    final left = shape.index * cellSize;
    return (left, 0.0, left + cellSize, cellSize);
  }

  static void _drawShapeCell(
    Canvas canvas,
    ParticleShape shape,
    double cx,
    double cy,
  ) {
    const baseRadius = 22.0;
    final fill = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final stroke = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    switch (shape) {
      case ParticleShape.circle:
        canvas.drawCircle(Offset(cx, cy), baseRadius, fill);

      case ParticleShape.bokeh:
        fill.color = const Color(0x33FFFFFF);
        canvas.drawCircle(Offset(cx, cy), 30.0, fill);
        fill.color = const Color(0x66FFFFFF);
        canvas.drawCircle(Offset(cx, cy), 21.0, fill);
        fill.color = const Color(0xE6FFFFFF);
        canvas.drawCircle(Offset(cx, cy), 12.0, fill);

      case ParticleShape.crystal:
        stroke.strokeWidth = 3.2;
        const arms = 6;
        const step = pi / 3;
        for (var i = 0; i < arms; i++) {
          final angle = i * step;
          final cosA = cos(angle);
          final sinA = sin(angle);
          canvas.drawLine(
            Offset(cx, cy),
            Offset(cx + cosA * baseRadius, cy + sinA * baseRadius),
            stroke,
          );
          final bx = cx + cosA * baseRadius * 0.58;
          final by = cy + sinA * baseRadius * 0.58;
          const branchLen = baseRadius * 0.34;
          canvas.drawLine(
            Offset(bx, by),
            Offset(
              bx + cos(angle + 0.6) * branchLen,
              by + sin(angle + 0.6) * branchLen,
            ),
            stroke,
          );
          canvas.drawLine(
            Offset(bx, by),
            Offset(
              bx + cos(angle - 0.6) * branchLen,
              by + sin(angle - 0.6) * branchLen,
            ),
            stroke,
          );
        }

      case ParticleShape.streak:
        // Horizontal capsule centered at (cx, cy); rotated by velocity at runtime.
        stroke.strokeWidth = 8.0;
        canvas.drawLine(
          Offset(cx - 24.0, cy),
          Offset(cx + 24.0, cy),
          stroke,
        );

      case ParticleShape.confetti:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: 38.0,
              height: 20.0,
            ),
            const Radius.circular(3.0),
          ),
          fill,
        );

      case ParticleShape.petal:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: 38.0,
            height: 21.0,
          ),
          fill,
        );
    }
  }

  /// Releases the underlying GPU texture.
  void dispose() => image.dispose();
}
