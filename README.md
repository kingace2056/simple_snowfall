# Simple Snowfall ❄️

[![Publish to pub.dev](https://github.com/kingace2056/simple_snowfall/actions/workflows/publish.yml/badge.svg)](https://github.com/kingace2056/simple_snowfall/actions/workflows/publish.yml)

A high-performance, zero-dependency Flutter particle and snowfall engine featuring **3D parallax depth**, **natural wind gusts**, **interactive pointer repel/vortex**, **smooth snowdrift accumulation**, and **ready-to-use seasonal presets**.

Built & maintained by **[SajiloTool](https://sajilotool.com)** — explore more free developer tools and utilities at **[sajilotool.com](https://sajilotool.com)**.

---

## ✨ What's New in v2.0.0

- **Zero-Rebuild 120fps Engine**: Physics run on a `Ticker` + `SnowfallController` (`CustomPainter(repaint: controller)`), so your widget tree never rebuilds per frame.
- **Delta-Time (`dt`) Physics**: Consistent speed across 60Hz, 90Hz, and 120Hz displays.
- **3D Parallax Depth**: Near, mid, and far particles automatically scale in size, speed, and opacity.
- **6 Particle Shapes**: `circle`, `crystal` (6-point snowflake), `bokeh`, `streak`, `confetti`, and `petal`.
- **6 Curated Presets**: `gentle`, `blizzard`, `twilightBokeh`, `crystalFrost`, `cherryBlossom`, and `confetti`.
- **Interactive Pointer Wind**: `InteractionMode.repel` and `InteractionMode.vortex` let users swirl or part snowflakes with touch/mouse.
- **Snowdrift Accumulation**: Optional bottom-edge snow buildup that grows organically and melts smoothly over time.
- **Runtime `SnowfallController`**: Call `play()`, `pause()`, `toggle()`, `burst(origin)`, `triggerGust(strength)`, or `clearAccumulation()` anytime.
- **`SnowfallOverlay` Widget**: Wrap any screen or widget without manually building a `Stack`.

---

## 📦 Installation

Add `simple_snowfall` to your `pubspec.yaml`:

```yaml
dependencies:
  simple_snowfall: ^2.0.0
```

Import it:

```dart
import 'package:simple_snowfall/simple_snowfall.dart';
```

*(v1.x imports via `package:simple_snowfall/snowfall.dart` remain supported.)*

---

## 🚀 Quick Start

### 1. Drop-in Overlay with a Preset

```dart
SnowfallOverlay(
  config: SnowfallPreset.crystalFrost,
  child: YourScreen(),
)
```

### 2. Custom Configuration & Controller

```dart
final controller = SnowfallController(
  config: SnowfallConfig(
    numberOfSnowflakes: 160,
    gravity: 75,
    shape: ParticleShape.bokeh,
    enableTwinkle: true,
    wind: const WindConfig(
      baseX: 18,
      gustStrength: 40,
      turbulence: 24,
    ),
    interaction: const InteractionConfig(
      mode: InteractionMode.vortex,
      radius: 120,
    ),
    accumulation: const AccumulationConfig(
      enabled: true,
      maxHeight: 48,
    ),
  ),
);

// Trigger interactive effects at runtime:
controller.burst(const Offset(180, 240), count: 30);
controller.triggerGust(150);
```

---

## 🎨 Built-in Presets

| Preset | Shape | Highlights |
| :--- | :--- | :--- |
| `SnowfallPreset.gentle` | `circle` | Soft winter snowfall with pointer repulsion |
| `SnowfallPreset.blizzard` | `streak` | Fast storm, strong gusts, and snowdrift accumulation |
| `SnowfallPreset.twilightBokeh` | `bokeh` | Large glowing spheres with twinkling opacity |
| `SnowfallPreset.crystalFrost` | `crystal` | Rotating 6-point snowflakes with crisp shimmer |
| `SnowfallPreset.cherryBlossom` | `petal` | Pink spring petals with vortex pointer swirl |
| `SnowfallPreset.confetti` | `confetti` | Multi-color celebratory confetti |

---

## 🧱 Architecture

The package is modularly organized under `lib/src/` for clarity and reusability:

- `controller/` — `SnowfallController` (`ChangeNotifier` driving `CustomPainter`)
- `physics/` — `SnowfallSimulation` (zero-allocation particle pool & `dt` physics)
- `rendering/` — `SnowPainter` & `ParticleRenderer` (reusable `Paint` objects)
- `models/` — `SnowfallConfig`, `SnowfallPreset`, `WindConfig`, `InteractionConfig`, `AccumulationConfig`, `Snowflake`
- `enums/` — `ParticleShape`, `InteractionMode`, `SnowfallStartPosition`
- `widgets/` — `SnowfallWidget` & `SnowfallOverlay`

---

## 🧪 Demo

![Demo GIF](images/demo.gif)

Run the interactive playground in `example/` to test presets, sliders, gusts, bursts, and snow accumulation live.

---

## 🔗 Links & Contact

- **Author Website**: [sarthakparajuli.com.np](https://sarthakparajuli.com.np)
- **SajiloTool**: [sajilotool.com](https://sajilotool.com)
- **Repository**: [github.com/kingace2056/simple_snowfall](https://github.com/kingace2056/simple_snowfall)
- **LinkedIn**: [Sarthak Parajuli](https://www.linkedin.com/in/sarthakparajuli/)
- **GitHub**: [kingace2056](https://github.com/kingace2056)

---

## 📄 License

Licensed under the MIT License — see [LICENSE](LICENSE) for details.
