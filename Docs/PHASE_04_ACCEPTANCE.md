# Phase 4 — High-End Graphics & World Design

## Implemented in the Godot project
- Three reusable 60m procedural world segments with tunnels, station signs, train carriage, bridge railings and city skyline.
- Original concrete, wet-floor, metallic rail, glass and cyan/gold emissive materials.
- Atmospheric fog, filmic tone mapping, glow, local tunnel lighting, rain, snow and dust particle modes.
- Speed-responsive camera follow and field-of-view changes.
- GPU-instanced repeated scenery, visibility-range controls and Low/Balanced/High graphics tiers with locally persisted settings.
- Exactly 50 distinct, imported, textured 3D character GLB assets in assets/characters/.
- Imported models have skinned meshes, a shared humanoid skeleton and 10 animation clips in the source pack. The project includes the CC0 1.0 license and asset source register alongside the models.
- All 50 character identities have unique in-game names and distinct model paths.
- Character Vault renders all 50 models as individual 3D portrait cards with dark portrait stages, illuminated cyan/gold halos, and a live full-size 3D preview.
- Selecting any card updates the large preview, saves the selected ID locally, and replaces the actual in-game runner model.
- Runner uses the imported rigged character and switches to the imported run/jump/idle animation clips when available.
- Automated tests load and instantiate all 50 GLB scenes, verify unique paths and names, find their humanoid skeletons and animation players, and check Garage portraits and selected runner integration.
- Automated tests also cover world recycling, GPU instancing, weather modes, graphics tiers, HUD visibility and scene boot.

## Premium home navigation update
- Added four top controls: Profile, Records, Controls and Settings.
- Added four bottom controls: Home, Run, Garage and Collection.
- Profile reads the currently selected offline runner; Records reads the live run score, distance and speed; Controls displays the real swipe/keyboard instructions; Settings explains the existing saved graphics tiers.
- Garage and Collection open the existing 50-character 3D vault; Run starts the current run; Home returns to the menu when the state machine permits.
- Added automated HUD assertions for top/bottom control count, home visibility and Profile/Records/Controls panel routing.
- Event economy, daily rewards, online leaderboard and paid shop are not claimed as implemented.

## Remaining acceptance gates
- Physical Android phone review is still required for visual framing, touch interaction, frame rate, memory and thermal behavior. CI cannot substitute for the actual target device.
- The subway environment and main menu/HUD still use a mix of procedural geometry and native Godot controls; they need a final art-directed polish pass after the character assets are reviewed on-device.
- The imported character pack uses a deliberate retro low-poly art style (not photorealistic AAA sculpting). The 50 assets are genuine rigged/textured 3D models with animations, not procedural primitive stand-ins.
- Canva editable design handoff has not been verified and is not claimed as complete.

## Latest verified automated build

Verified branch: `godot-phase-04-vip-character-garage`
Verified commit: `f68559186f2b76c8b86ad1f80ce762d9fe7d625f`

- Godot validation workflow: https://github.com/myrules3377/Famous-subway-runner-game/actions/runs/50328988168
- Android debug APK workflow: https://github.com/myrules3377/Famous-subway-runner-game/actions/runs/50328988202
- APK artifact ID: `17241970483` (GitHub Actions artifact; expires 2027-01-01)

Both workflows completed successfully for the exact commit above. Godot 4.3 imported and parsed the project, all foundation, movement, gameplay, character catalog and Phase 4 tests passed, and the 3D boot scene launched under software OpenGL. The Android workflow exported an installable debug APK and uploaded it as an artifact.

## Not yet accepted / honest limitations

- Physical Android phone review has not been performed. Touch layout, visual framing, frame rate, memory use and thermal behavior remain unverified on the user's Tecno phone.
- The current 50-model pack is documented as retro low-poly 3D, not photorealistic AAA characters. It should not be represented as the user's exact Canva reference art.
- Canva editable design handoff is not verified.
- The top and bottom navigation is implemented, but the four Collection/Garage actions currently open the same 50-runner vault; a separate collectible inventory is not implemented.
- A successful CI APK export proves build/export, not that the APK has been installed and visually accepted on a physical device.
