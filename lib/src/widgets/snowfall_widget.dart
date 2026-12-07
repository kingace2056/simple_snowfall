import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../controller/snowfall_controller.dart';
import '../enums/interaction_mode.dart';
import '../models/snowfall_config.dart';
import '../models/snowfall_preset.dart';
import '../rendering/particle_atlas.dart';
import '../rendering/snow_painter.dart';

/// Renders a hardware-accelerated, zero-rebuild snowfall or particle effect.
///
/// Provide a [config] (or one of [SnowfallPreset]'s presets) and optionally a
/// [controller] for runtime control (`pause`, `play`, `burst`, `triggerGust`).
class SnowfallWidget extends StatefulWidget {
  /// Simulation configuration. Defaults to [SnowfallPreset.gentle].
  final SnowfallConfig config;

  /// Optional external controller. If omitted, an internal one is managed.
  final SnowfallController? controller;

  /// Optional fixed size. When omitted, fills the available parent constraints.
  final Size? size;

  /// Legacy v1 convenience override for particle count.
  final int? numberOfSnowflakes;

  /// Legacy v1 convenience override for horizontal wind speed.
  final double? windIntensity;

  /// Legacy v1 convenience override for downward fall speed.
  final double? gravity;

  /// Creates a [SnowfallWidget].
  const SnowfallWidget({
    super.key,
    this.config = SnowfallPreset.gentle,
    this.controller,
    this.size,
    this.numberOfSnowflakes,
    this.windIntensity,
    this.gravity,
  });

  @override
  State<SnowfallWidget> createState() => _SnowfallWidgetState();
}

class _SnowfallWidgetState extends State<SnowfallWidget>
    with SingleTickerProviderStateMixin {
  late SnowfallController _controller;
  late bool _ownsController;
  late ParticleAtlas _atlas;
  late Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  SnowfallConfig get _effectiveConfig {
    var cfg = widget.config;
    if (widget.numberOfSnowflakes != null ||
        widget.gravity != null ||
        widget.windIntensity != null) {
      cfg = cfg.copyWith(
        numberOfSnowflakes: widget.numberOfSnowflakes ?? cfg.numberOfSnowflakes,
        gravity: widget.gravity ?? cfg.gravity,
        wind: widget.windIntensity != null
            ? cfg.wind.copyWith(baseX: widget.windIntensity!)
            : cfg.wind,
      );
    }
    return cfg;
  }

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SnowfallController(config: _effectiveConfig);
    if (widget.controller != null) {
      _controller.updateConfig(_effectiveConfig);
    }

    _atlas = ParticleAtlas.create();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(covariant SnowfallWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      if (_ownsController) {
        _controller.dispose();
      }
      _ownsController = widget.controller == null;
      _controller =
          widget.controller ?? SnowfallController(config: _effectiveConfig);
    }

    if (widget.config != oldWidget.config ||
        widget.numberOfSnowflakes != oldWidget.numberOfSnowflakes ||
        widget.gravity != oldWidget.gravity ||
        widget.windIntensity != oldWidget.windIntensity) {
      _controller.updateConfig(_effectiveConfig);
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    _controller.tick(dt);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _atlas.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInteractive =
        _controller.config.interaction.mode != InteractionMode.none;

    Widget paintArea = LayoutBuilder(
      builder: (context, constraints) {
        final resolvedSize = widget.size ??
            Size(
              constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width,
              constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : MediaQuery.sizeOf(context).height,
            );

        _controller.updateViewportSize(resolvedSize);

        return RepaintBoundary(
          child: CustomPaint(
            size: resolvedSize,
            painter: SnowPainter(_controller, _atlas),
          ),
        );
      },
    );

    if (!isInteractive) {
      return IgnorePointer(child: paintArea);
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _controller.setPointerPosition(e.localPosition),
      onPointerMove: (e) => _controller.setPointerPosition(e.localPosition),
      onPointerHover: (e) => _controller.setPointerPosition(e.localPosition),
      onPointerUp: (_) => _controller.setPointerPosition(null),
      onPointerCancel: (_) => _controller.setPointerPosition(null),
      child: IgnorePointer(child: paintArea),
    );
  }
}
