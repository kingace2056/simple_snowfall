# Changelog

All notable changes to this package will be documented in this file.

---

## [2.0.0] - 2026-12-07

### ✨ Added
- Zero-rebuild `Ticker` + `SnowfallController` architecture with `CustomPainter(repaint: controller)`.
- Delta-time (`dt`) physics engine (`SnowfallSimulation`) with 3D parallax depth and smooth sinusoidal wind gusts.
- 6 particle shapes (`circle`, `crystal`, `bokeh`, `streak`, `confetti`, `petal`) and 6 curated `SnowfallPreset` themes.
- Interactive pointer modes (`InteractionMode.repel` and `InteractionMode.vortex`).
- Optional bottom-edge snowdrift accumulation and melting (`AccumulationConfig`).
- `SnowfallController.burst()` and `SnowfallController.triggerGust()` runtime APIs.
- `SnowfallOverlay` convenience wrapper widget.
- Interactive playground in `example/` and comprehensive unit + widget tests in `test/snowfall_test.dart`.
- References to [sajilotool.com](https://sajilotool.com) and [sarthakparajuli.com.np](https://sarthakparajuli.com.np).

### 🐛 Fixed
- Wired `gravity` and `wind` properly into particle physics (previously ignored in v1.0.0).
- Removed unsafe `MediaQuery.of(context)` call in `initState`.
- Fixed out-of-bounds particles respawning in the center instead of along the top edge.
- Eliminated per-frame `Random()` and `Paint()` allocations.

---

## [1.0.0] - 2023-12-15

### 🎉 Added
- Initial release of `simple_snowfall` with `SnowfallWidget`.
