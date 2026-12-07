import 'package:flutter/widgets.dart';

import '../controller/snowfall_controller.dart';
import '../models/snowfall_config.dart';
import '../models/snowfall_preset.dart';
import 'snowfall_widget.dart';

/// Convenience widget that layers a [SnowfallWidget] over or behind [child].
class SnowfallOverlay extends StatelessWidget {
  /// Content displayed alongside the snowfall effect.
  final Widget child;

  /// Simulation configuration. Defaults to [SnowfallPreset.gentle].
  final SnowfallConfig config;

  /// Optional controller for runtime playback, bursts, and gusts.
  final SnowfallController? controller;

  /// When `true` (default), particles render in front of [child].
  /// When `false`, particles render behind [child].
  final bool foreground;

  /// Creates a [SnowfallOverlay].
  const SnowfallOverlay({
    super.key,
    required this.child,
    this.config = SnowfallPreset.gentle,
    this.controller,
    this.foreground = true,
  });

  @override
  Widget build(BuildContext context) {
    final snowLayer = Positioned.fill(
      child: SnowfallWidget(
        config: config,
        controller: controller,
      ),
    );

    return Stack(
      children: foreground ? [child, snowLayer] : [snowLayer, child],
    );
  }
}
