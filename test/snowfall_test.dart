import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_snowfall/simple_snowfall.dart';

void main() {
  group('SnowfallSimulation', () {
    test('initializes expected particle count once viewport is set', () {
      final sim = SnowfallSimulation(
        config: const SnowfallConfig(numberOfSnowflakes: 50),
        random: Random(42),
      );

      expect(sim.particles, isEmpty);
      sim.updateViewportSize(const Size(400, 800));
      expect(sim.particles.length, 50);

      sim.updateConfig(const SnowfallConfig(numberOfSnowflakes: 80));
      expect(sim.particles.length, 80);

      sim.updateConfig(const SnowfallConfig(numberOfSnowflakes: 30));
      expect(sim.particles.length, 30);
    });

    test('moves particles downward with gravity and clamps large dt', () {
      final sim = SnowfallSimulation(
        config: const SnowfallConfig(
          numberOfSnowflakes: 1,
          gravity: 100.0,
          startPosition: SnowfallStartPosition.top,
          wind: WindConfig(baseX: 0, gustStrength: 0, turbulence: 0),
          enableParallax: false,
        ),
        random: Random(1),
      )..updateViewportSize(const Size(400, 800));

      final initialY = sim.particles.first.y;
      sim.step(0.02);
      expect(sim.particles.first.y, closeTo(initialY + 2.0, 0.01));

      // Huge dt (e.g. 10 seconds) should be clamped to 0.05s max.
      final beforeClampY = sim.particles.first.y;
      sim.step(10.0);
      expect(sim.particles.first.y, closeTo(beforeClampY + 5.0, 0.01));
    });

    test('burst spawns temporary particles that clean up when exiting', () {
      final sim = SnowfallSimulation(
        config: const SnowfallConfig(
          numberOfSnowflakes: 5,
          gravity: 400.0,
          wind: WindConfig(baseX: 0, gustStrength: 0, turbulence: 0),
          enableParallax: false,
        ),
        random: Random(7),
      )..updateViewportSize(const Size(200, 200));

      sim.burst(const Offset(100, 180), count: 12);
      expect(sim.particles.length, 17);

      // Step enough times for burst particles to fall out of bounds.
      for (var i = 0; i < 60; i++) {
        sim.step(0.05);
      }

      expect(sim.particles.length, 5);
    });

    test('pointer repulsion applies outward velocity to nearby particles', () {
      final sim = SnowfallSimulation(
        config: const SnowfallConfig(
          numberOfSnowflakes: 1,
          gravity: 0,
          wind: WindConfig(baseX: 0, gustStrength: 0, turbulence: 0),
          interaction: InteractionConfig(
            mode: InteractionMode.repel,
            radius: 100,
            strength: 500,
          ),
        ),
        random: Random(3),
      )..updateViewportSize(const Size(400, 400));

      final flake = sim.particles.first;
      flake.x = 220;
      flake.y = 200;

      sim.setPointerPosition(const Offset(200, 200));
      sim.step(0.016);

      expect(flake.vx, greaterThan(0));
    });

    test('snow accumulation grows on landing and clears on demand', () {
      final sim = SnowfallSimulation(
        config: const SnowfallConfig(
          numberOfSnowflakes: 10,
          gravity: 800,
          startPosition: SnowfallStartPosition.bottom,
          wind: WindConfig(baseX: 0, gustStrength: 0, turbulence: 0),
          accumulation: AccumulationConfig(
            enabled: true,
            maxHeight: 40,
            growthRate: 2.0,
            meltRate: 0.0,
          ),
        ),
        random: Random(9),
      )..updateViewportSize(const Size(300, 300));

      for (var i = 0; i < 10; i++) {
        sim.step(0.05);
      }

      expect(sim.accumulationBuckets.any((h) => h > 0), isTrue);

      sim.clearAccumulation();
      expect(sim.accumulationBuckets.every((h) => h == 0), isTrue);
    });
  });

  group('SnowfallController', () {
    test('play, pause, and toggle control tick progression', () {
      final controller = SnowfallController(
        config: const SnowfallConfig(numberOfSnowflakes: 10),
      );
      controller.updateViewportSize(const Size(300, 300));

      expect(controller.isPlaying, isTrue);
      controller.pause();
      expect(controller.isPlaying, isFalse);

      final beforeTime = controller.simulation.elapsedTime;
      controller.tick(0.016);
      expect(controller.simulation.elapsedTime, beforeTime);

      controller.toggle();
      expect(controller.isPlaying, isTrue);
      controller.tick(0.016);
      expect(controller.simulation.elapsedTime, greaterThan(beforeTime));

      controller.dispose();
    });
  });

  group('SnowfallWidget & SnowfallOverlay', () {
    testWidgets('renders SnowfallWidget with presets and legacy props',
        (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 400,
            child: SnowfallWidget(
              config: SnowfallPreset.crystalFrost,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 32));
      expect(find.byType(SnowfallWidget), findsOneWidget);

      // Verify v1 legacy parameters still work seamlessly.
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SnowfallWidget(
            numberOfSnowflakes: 40,
            gravity: 50,
            windIntensity: 15,
            size: Size(300, 400),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 32));
      expect(find.byType(CustomPaint), findsOneWidget);
    });

    testWidgets('SnowfallOverlay layers snow around child', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 400,
            child: SnowfallOverlay(
              config: SnowfallPreset.cherryBlossom,
              child: Text('Winter Mode'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 32));
      expect(find.text('Winter Mode'), findsOneWidget);
      expect(find.byType(SnowfallWidget), findsOneWidget);
    });
  });
}
