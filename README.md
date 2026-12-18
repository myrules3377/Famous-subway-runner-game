# SUBWAY NEXUS

An original 3D endless-runner adventure for Android, built with **Godot 4.3 + GDScript**.

## Current Godot branches
- Phase 1 foundation: `godot-phase-01-foundation`
- Phase 2 movement and parkour: `godot-phase-02-movement-parkour`
- Phase 3 dynamic gameplay director: `godot-phase-03-gameplay-director`

## Phase 3 gameplay
The Gameplay Director measures distance, increases speed and difficulty, creates procedural obstacle waves, guarantees at least one clear lane per wave, removes passed hazards and repositions the track segment for endless running.

## Controls
- Swipe left/right: change lane.
- Swipe up: jump over low barriers.
- Swipe down: slide under overhead gates.
- Keyboard: A/Left, D/Right, Space, S, Escape.

The project uses original primitive geometry and does not include protected Subway Surfers assets.

## Phase 3.5 — Offline Character Garage

- Replaces the unimplemented AI photo-to-3D research feature with an original, fully offline procedural character system.
- Includes 50 selectable runner identities generated from Godot primitive meshes, material palettes, hair styles, outfit accents and accessories.
- Character selection is saved locally in the existing versioned profile.
- No model download, cloud service, paid AI license or third-party character asset is required.
- The selected runner is built locally at runtime and uses a lightweight procedural running animation.
- All characters are original game designs and do not reproduce protected commercial characters.

### Character controls
- Open **Character Garage** from the main menu.
- Scroll through the 50 runners and tap one to select it.
- The selected character is saved on the device and appears in gameplay.


# Phase 4 — High-End Graphics & World Design

## Scope
- Original procedural 3D subway tunnels, stations, rail infrastructure, bridge sections and distant city skyline.
- PBR-style materials for concrete, metal, glass, wet track surfaces and emissive cyan/gold accents.
- Atmospheric fog, filmic tone mapping, glow and dynamic tunnel lighting.
- Rain, snow and dust particle weather, with distance-based weather transitions.
- Cinematic camera follow and speed-responsive field-of-view transitions.
- Recycled modular world segments, GPU-instanced repeated scenery and distance-based visibility ranges.
- Three graphics quality tiers with scalable fog, glow, lighting, shadows and particle counts for Android devices.
- Original geometry only; no protected commercial game assets or external paid asset packs.

## Acceptance
- [ ] Godot 4.3 project import and GDScript parsing.
- [ ] Phases 1, 2, 3 and 3.5 regression tests.
- [ ] Phase 4 world-generation, segment-recycling, weather-mode and graphics-quality tests.
- [ ] 3D scene boot under software OpenGL.
- [ ] Android debug APK export.
- [ ] Physical Android device visual/performance test remains a release gate and must not be claimed without device evidence.

## Performance design
- Three reusable 60m segments keep the visible world ahead of the runner.
- Repeated sleepers, rails, tunnel pillars, beams, fixtures and skyline buildings use MultiMesh GPU instancing.
- Low, balanced and high graphics tiers scale particle count, fog, glow, local lights and directional shadows.
- The game retains the GL Compatibility renderer for broad Android reach.

## Verification honesty
CI validates parsing, deterministic world-system behavior, scene boot and Android APK export. It does not prove every phone can sustain high graphics settings or that the visual quality is identical across devices.
