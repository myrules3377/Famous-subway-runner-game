# Phase 4 — High-End Graphics & World Design

## Implemented in the repository (new changes await CI validation)
- Three reusable 60m procedural world segments.
- Subway tunnel sections, station signs, parked train carriage, bridge railings and distant city skyline.
- Original procedural concrete, wet-floor, metallic rail, glass and cyan/gold emissive materials.
- Atmospheric fog, filmic tone mapping, glow and local tunnel lights.
- Rain, snow and dust particle modes with distance-based transitions.
- Speed-responsive camera follow and field-of-view changes.
- GPU-instanced repeated scenery and visibility-range controls.
- Low, Balanced and High graphics tiers with locally persisted settings.
- 50 offline character identities generated from original procedural 3D meshes and material palettes.\n- Character models enhanced with layered outfit panels, metallic trims, shoe details, wrist guards, face accessories, and varied head accessories.\n- Character Garage restyled with a gold/cyan VIP vault treatment and a larger live 3D preview.
- Game-over state and graphics-button visibility rules are covered by the Phase 4 regression test.

## Known visual-quality gaps — NOT complete yet
- The 50 runners remain procedural mesh-based stylized models. The new details improve their 3D presentation, but they are not professionally sculpted, textured, skinned or skeleton-rigged production character assets.\n- The 50 character cards still use text/number identity labels rather than individual rendered portrait thumbnails; only the featured character has a live 3D viewport preview.
- Character Garage has a larger live 3D preview and VIP-styled selection cards, but individual card thumbnails and a fully art-directed character selection screen remain outstanding.
- The current home screen and gameplay HUD use basic native Godot controls. A complete, visually reviewed premium UI/UX pass is still required.
- A Canva design board is being generated separately; its final editable link has not yet been added to this repository.
- The current world is procedural block/mesh scenery, not a finished art-directed environment with production-quality authored assets.

## Automated verification (latest checked run)
- [x] Godot 4.3 import and GDScript parse.
- [x] Phase 1 foundation tests.
- [x] Phase 2 movement and parkour tests.
- [x] Phase 3 gameplay director tests.
- [x] Phase 3.5 offline character catalog tests.
- [x] Phase 4 world design, weather, graphics-tier, recycling, character-presence and HUD visibility regression tests.
- [x] 3D scene boot under software OpenGL.
- [x] Android debug APK export and artifact upload.

Latest verified validation run (before the VIP garage branch changes): https://github.com/myrules3377/Famous-subway-runner-game/actions/runs/50209341899
Latest verified Android export run: https://github.com/myrules3377/Famous-subway-runner-game/actions/runs/50209341952
APK artifact: https://api.github.com/repos/myrules3377/Famous-subway-runner-game/actions/artifacts/17187138208/zip
Verified commit: 770a41e0eb08dc93f31a26927768efad0f9a6779

## Remaining acceptance gates
- [ ] Production-quality original character models, rigging and animation, or a clearly approved procedural-art target.\n- [ ] Validate new character accessories and materials in Godot 4.3 import/scene boot CI.
- [ ] Visual character cards and a full character preview/selection experience.
- [ ] Full premium UI/UX redesign for home, pause, gameplay HUD, settings and game-over states.
- [ ] Final editable Canva design link added and visual handoff reviewed.
- [ ] Install and inspect the latest APK on a physical Android phone.
- [ ] Measure frame rate, heat and memory in Low/Balanced/High on the target phone.
- [ ] Confirm weather and lighting transitions remain smooth on the target phone.

CI success proves the automated checks and APK export completed. It does not prove the game has production-quality art or that the APK has been visually/performance-tested on a physical Android device. Phase 4 must remain open until the remaining acceptance gates are satisfied.
