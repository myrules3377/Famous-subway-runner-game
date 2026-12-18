# Phase 4 — High-End Graphics & World Design

## Implemented
- Three reusable 60m procedural world segments.
- Subway tunnels, station signs, parked train carriage, bridge railings and distant city skyline.
- Original PBR-style concrete, wet floor, metallic rail, glass and emissive cyan/gold materials.
- Atmospheric fog, filmic tone mapping, glow and local tunnel lights.
- Rain, snow and dust weather effects with distance-based transitions.
- Speed-responsive cinematic camera height, distance and field-of-view.
- GPU-instanced rails, sleepers, pillars, beams, lights and skyline structures.
- Visibility range culling for instanced scenery.
- Low, Balanced and High graphics controls in the main menu; settings persist locally.
- Android-friendly GL Compatibility renderer retained.

## Device screenshot repair — implementation update
- Rebuilt the game-over state as a dark cyan/gold bordered card with a single clear Play Again action.
- Graphics quality controls now appear only in the main menu; they are hidden during running, pause and game-over states so they cannot cover the runner or gameplay.
- Pause control is shown only while running or paused.
- Applied a consistent dark glass / cyan / gold style to primary and graphics buttons.
- Improved the original procedural runner with camera-facing facial features, jacket details, belt, shoe layers, cap silhouette and backpack placement.
- Added regression assertions for character detail presence and HUD visibility across menu, running and game-over states.
- Created an editable Canva visual design reference for the game's visual identity, home screen, in-run HUD and game-over/character presentation. The Canva reference is a design artifact; Godot runtime UI remains implemented in native Controls for responsive scaling.

## Automated acceptance
- [x] Godot 4.3 import and parse.
- [x] Phase 1 foundation tests.
- [x] Phase 2 movement tests.
- [x] Phase 3 gameplay tests.
- [x] Phase 3.5 character catalog tests.
- [ ] Phase 4 visual/HUD regression tests (rerun required after the autoload-test fix).
- [x] 3D scene boot under software OpenGL.
- [ ] Android debug APK export for the latest visual-repair commit.

## Device-only acceptance
- [ ] Install and visually inspect on a physical Android phone, including the revised game-over layout and character readability.
- [ ] Measure frame rate, heat and memory in Low/Balanced/High.
- [ ] Confirm weather and lighting transitions remain smooth on target devices.

CI cannot replace the physical Android checks above. Phase 4 must not be reported fully device-verified until those checks are performed.
