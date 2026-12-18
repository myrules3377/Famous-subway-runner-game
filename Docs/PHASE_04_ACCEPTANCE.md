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

## Automated acceptance
- [ ] Godot 4.3 import and parse.
- [ ] Phase 1 foundation tests.
- [ ] Phase 2 movement tests.
- [ ] Phase 3 gameplay tests.
- [ ] Phase 3.5 character catalog tests.
- [ ] Phase 4 world design and graphics UI tests.
- [ ] 3D scene boot under software OpenGL.
- [ ] Android debug APK export.

## Device-only acceptance
- [ ] Install and visually inspect on a physical Android phone.
- [ ] Measure frame rate, heat and memory in Low/Balanced/High.
- [ ] Confirm weather and lighting transitions remain smooth on target devices.

CI cannot replace the physical Android checks above. Phase 4 must not be reported fully device-verified until those checks are performed.
