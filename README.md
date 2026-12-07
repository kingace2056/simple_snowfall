# Simple Snowfall ❄️ — High-Performance Flutter Snowfall & Particle Engine

[![Publish to pub.dev](https://github.com/kingace2056/simple_snowfall/actions/workflows/publish.yml/badge.svg)](https://github.com/kingace2056/simple_snowfall/actions/workflows/publish.yml)
[![pub package](https://img.shields.io/pub/v/simple_snowfall.svg)](https://pub.dev/packages/simple_snowfall)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A **zero-dependency, 120fps Flutter snowfall animation and particle system** powered by GPU-batched `Canvas.drawRawAtlas` rendering. Add realistic falling snow, winter frost crystals, glowing bokeh, cherry blossoms, or celebratory confetti to any Flutter app—with **3D parallax depth**, **wind gusts**, **touch/mouse swirl**, and **smooth snowdrift accumulation**.

> Built by **[Sarthak Parajuli](https://sarthakparajuli.com.np)** • More free developer utilities at **[sajilotool.com](https://sajilotool.com)**

---

## 🎯 Why Simple Snowfall v2.0?

Most Flutter snowfall widgets rebuild the widget tree every frame and call `canvas.drawCircle()` in a loop, causing frame drops past a few hundred flakes. **Simple Snowfall** is engineered for speed and visual polish:

- **⚡ Single-Draw-Call GPU Batching**: Pre-renders all particle shapes into a GPU-resident `ui.Image` sprite sheet (`ParticleAtlas`) and submits thousands of particles in one `Canvas.drawRawAtlas` call using zero-copy `Float32List` / `Int32List` buffers.
- **🔄 Zero Widget Rebuilds**: Physics advance on a `Ticker` inside `SnowfallController` (`CustomPainter(repaint: controller)`), keeping your app's widget tree completely untouched at 60Hz–120Hz.
- **⏱️ Delta-Time (`dt`) Physics**: Frame-rate independent motion—identical speed on 60Hz, 90Hz, and 120Hz ProMotion displays.
- **🌌 3D Parallax & Twinkle**: Near, mid, and far layers automatically scale size, fall speed, wind sensitivity, and alpha shimmer.
- **👆 Interactive Pointer Wind**: `InteractionMode.repel` and `InteractionMode.vortex` let users part or swirl particles with finger/mouse movement without blocking taps on UI controls underneath.
- **🏔️ Organic Snowdrift Accumulation**: Optional bottom-edge snow buildup rendered as a smooth quadratic Bézier curve that grows as flakes land and melts gradually over time.
- **🪶 Zero Runtime Dependencies**: Pure Flutter (`package:flutter/widgets.dart`)—works with Material, Cupertino, and custom `WidgetsApp` setups on iOS, Android, Web, macOS, Windows, and Linux.

---

## 📦 Installation

Add `simple_snowfall` to your `pubspec.yaml`:

```yaml
dependencies:
  simple_snowfall: ^2.0.0
```

Import the package:

```dart
import 'package:simple_snowfall/simple_snowfall.dart';
```

*(Existing v1.x imports via `package:simple_snowfall/snowfall.dart` continue to work.)*

---

## 🚀 Quick Start

### 1. One-Line Seasonal Overlay

Wrap any screen or widget with `SnowfallOverlay` using a built-in preset:

```dart
SnowfallOverlay(
  config: SnowfallPreset.crystalFrost,
  child: const MyHomePage(),
)
```

### 2. Full Custom Configuration & Runtime Controller

Use `SnowfallController` to pause/resume, trigger wind gusts, or spawn particle bursts on tap:

```dart
final controller = SnowfallController(
  config: SnowfallConfig(
    numberOfSnowflakes: 400,
    gravity: 75,
    shape: ParticleShape.bokeh,
    enableParallax: true,
    enableTwinkle: true,
    wind: const WindConfig(
      baseX: 18,
      gustStrength: 45,
      gustFrequency: 0.18,
      turbulence: 24,
    ),
    interaction: const InteractionConfig(
      mode: InteractionMode.vortex,
      radius: 120,
      strength: 420,
    ),
    accumulation: const AccumulationConfig(
      enabled: true,
      maxHeight: 48,
    ),
  ),
);

// Control playback and trigger effects anytime:
controller.burst(const Offset(180, 240), count: 30);
controller.triggerGust(160);
controller.toggle(); // pause / play
controller.clearAccumulation();
```

### 3. Legacy v1.x Compatibility

Upgrading from `1.0.0`? Existing `SnowfallWidget` parameters still work out of the box:

```dart
SnowfallWidget(
  numberOfSnowflakes: 120,
  gravity: 65,
  windIntensity: 15,
  size: MediaQuery.sizeOf(context),
)
```

---

## 🎨 Built-in Presets & Shapes

### Presets (`SnowfallPreset`)

| Preset | Particle Shape | Best For |
| :--- | :--- | :--- |
| `SnowfallPreset.gentle` | `ParticleShape.circle` | Cozy winter backgrounds & holiday UIs |
| `SnowfallPreset.blizzard` | `ParticleShape.streak` | High-wind snowstorms with snowdrift buildup |
| `SnowfallPreset.twilightBokeh` | `ParticleShape.bokeh` | Soft glowing lights & dreamy dark themes |
| `SnowfallPreset.crystalFrost` | `ParticleShape.crystal` | Crisp rotating 6-point winter snowflakes |
| `SnowfallPreset.cherryBlossom` | `ParticleShape.petal` | Spring sakura petals with vortex swirl |
| `SnowfallPreset.confetti` | `ParticleShape.confetti` | Celebrations, achievements & launch screens |

---

## ⚙️ Configuration Reference

- **`SnowfallConfig`**: `numberOfSnowflakes`, `gravity`, `minRadius`, `maxRadius`, `colors`, `shape`, `startPosition`, `wind`, `interaction`, `accumulation`, `enableParallax`, `enableTwinkle`.
- **`WindConfig`**: `baseX`, `baseY`, `gustStrength`, `gustFrequency`, `turbulence`.
- **`InteractionConfig`**: `mode` (`none`, `repel`, `vortex`), `radius`, `strength`.
- **`AccumulationConfig`**: `enabled`, `maxHeight`, `growthRate`, `meltRate`, `color`.
- **`SnowfallController`**: `play()`, `pause()`, `toggle()`, `burst(origin, {count})`, `triggerGust(strengthX)`, `updateConfig(config)`, `clearAccumulation()`.

---

## 🧱 Modular Package Architecture

```text
lib/
├── simple_snowfall.dart          # Main package export
├── snowfall.dart                 # Legacy v1.x export alias
└── src/
    ├── controller/               # SnowfallController (ChangeNotifier)
    ├── enums/                    # ParticleShape, InteractionMode, SnowfallStartPosition
    ├── models/                   # Immutable configs, presets & pooled Snowflake state
    ├── physics/                  # Delta-time SnowfallSimulation engine
    ├── rendering/                # ParticleAtlas (ui.Image) & drawRawAtlas SnowPainter
    └── widgets/                  # SnowfallWidget & SnowfallOverlay
```

---

## 🧪 Demo & Interactive Playground

![Simple Snowfall Demo](images/demo.gif)

Run the `example/` app to test all 6 presets, adjust up to **5,000 particles** live, trigger wind gusts, toggle snowdrift accumulation, and try pointer repel/vortex modes.

---

## 🔗 Links & Author

- **Author Portfolio**: [sarthakparajuli.com.np](https://sarthakparajuli.com.np)
- **Developer Tools**: [sajilotool.com](https://sajilotool.com)
- **GitHub Repository**: [kingace2056/simple_snowfall](https://github.com/kingace2056/simple_snowfall)
- **LinkedIn**: [Sarthak Parajuli](https://www.linkedin.com/in/sarthakparajuli/)

---

## 📄 License

Licensed under the MIT License — see [LICENSE](LICENSE) for details.
