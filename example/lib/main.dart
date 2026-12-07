import 'package:material_ui/material_ui.dart';
import 'package:simple_snowfall/simple_snowfall.dart';

void main() {
  runApp(const SimpleSnowfallExampleApp());
}

class SimpleSnowfallExampleApp extends StatelessWidget {
  const SimpleSnowfallExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simple Snowfall v2.0 Playground',
      theme: ThemeData.dark(useMaterial3: true),
      home: const SnowfallPlaygroundPage(),
    );
  }
}

class SnowfallPlaygroundPage extends StatefulWidget {
  const SnowfallPlaygroundPage({super.key});

  @override
  State<SnowfallPlaygroundPage> createState() => _SnowfallPlaygroundPageState();
}

class _SnowfallPlaygroundPageState extends State<SnowfallPlaygroundPage> {
  final SnowfallController _controller = SnowfallController(
    config: SnowfallPreset.gentle,
  );

  String _activePreset = 'Gentle';
  bool _showControls = true;

  static const Map<String, SnowfallConfig> _presets = {
    'Gentle': SnowfallPreset.gentle,
    'Blizzard': SnowfallPreset.blizzard,
    'Bokeh': SnowfallPreset.twilightBokeh,
    'Crystal': SnowfallPreset.crystalFrost,
    'Blossom': SnowfallPreset.cherryBlossom,
    'Confetti': SnowfallPreset.confetti,
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectPreset(String name) {
    setState(() => _activePreset = name);
    _controller.updateConfig(_presets[name]!);
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _controller.config;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0B132B),
              Color(0xFF1C2541),
              Color(0xFF3A506B),
            ],
          ),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapUp: (details) => _controller.burst(details.localPosition),
          child: SnowfallOverlay(
            controller: _controller,
            config: cfg,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const Spacer(),
                    if (_showControls) _buildControlPanel(cfg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Simple Snowfall v2.0',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Tap to burst • Drag to swirl • sajilotool.com • sarthakparajuli.com.np',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: () => setState(() => _showControls = !_showControls),
          icon: Icon(_showControls ? Icons.visibility_off : Icons.tune),
          tooltip: _showControls ? 'Hide controls' : 'Show controls',
        ),
      ],
    );
  }

  Widget _buildControlPanel(SnowfallConfig cfg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _presets.keys.map((name) {
                final selected = name == _activePreset;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(name),
                    selected: selected,
                    onSelected: (_) => _selectPreset(name),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          _sliderRow(
            label: 'Flakes: ${cfg.numberOfSnowflakes}',
            value: cfg.numberOfSnowflakes.toDouble(),
            min: 20,
            max: 5000,
            onChanged: (v) => setState(() {
              _controller.updateConfig(
                cfg.copyWith(numberOfSnowflakes: v.round()),
              );
            }),
          ),
          _sliderRow(
            label: 'Gravity: ${cfg.gravity.round()}',
            value: cfg.gravity,
            min: 15,
            max: 260,
            onChanged: (v) => setState(() {
              _controller.updateConfig(cfg.copyWith(gravity: v));
            }),
          ),
          _sliderRow(
            label: 'Wind: ${cfg.wind.baseX.round()}',
            value: cfg.wind.baseX,
            min: -180,
            max: 180,
            onChanged: (v) => setState(() {
              _controller.updateConfig(
                cfg.copyWith(wind: cfg.wind.copyWith(baseX: v)),
              );
            }),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => setState(_controller.toggle),
                icon: Icon(
                  _controller.isPlaying ? Icons.pause : Icons.play_arrow,
                ),
                label: Text(_controller.isPlaying ? 'Pause' : 'Play'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _controller.triggerGust(160),
                icon: const Icon(Icons.air),
                label: const Text('Gust'),
              ),
              FilterChip(
                label: const Text('Accumulate'),
                selected: cfg.accumulation.enabled,
                onSelected: (enabled) => setState(() {
                  _controller.updateConfig(
                    cfg.copyWith(
                      accumulation: cfg.accumulation.copyWith(enabled: enabled),
                    ),
                  );
                }),
              ),
              SegmentedButton<InteractionMode>(
                segments: const [
                  ButtonSegment(
                    value: InteractionMode.none,
                    label: Text('Off'),
                  ),
                  ButtonSegment(
                    value: InteractionMode.repel,
                    label: Text('Repel'),
                  ),
                  ButtonSegment(
                    value: InteractionMode.vortex,
                    label: Text('Vortex'),
                  ),
                ],
                selected: {cfg.interaction.mode},
                onSelectionChanged: (modes) => setState(() {
                  _controller.updateConfig(
                    cfg.copyWith(
                      interaction: cfg.interaction.copyWith(mode: modes.first),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
