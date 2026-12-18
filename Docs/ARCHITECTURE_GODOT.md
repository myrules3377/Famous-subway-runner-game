# Subway Nexus — Godot Architecture

## Engine baseline
- Godot 4.3 stable
- GDScript, typed where practical
- 3D project with GL Compatibility renderer for broad Android device reach
- Portrait 720 × 1280 design viewport; UI scales with the display

## Runtime ownership
- `GameBootstrap`: startup coordination and baseline keyboard mappings.
- `GameStateMachine`: authoritative BOOT, MENU, RUNNING, PAUSED and GAME_OVER states.
- `EventBus`: typed signals for decoupled gameplay/UI communication.
- `SaveService`: versioned local JSON profile with temporary write and backup recovery.
- `SettingsService`: persisted audio, gameplay and graphics preferences.

## Phase 4 world rendering
- WorldBuilder owns three recyclable procedural environment segments, weather particles, PBR-style material palette, local lights and quality scaling.
- Repeated scenery is rendered with MultiMesh; the main scene retains GL Compatibility for Android reach.

## Scene map
- `scenes/boot.tscn`: minimal 3D boot scene, track, placeholder runner, camera, light and title HUD.
- `scripts/`: runtime systems separated by responsibility.
- `tests/`: headless foundation smoke tests.

## Design constraints
- Keep original characters, environments, sounds and branding.
- Do not copy Subway Surfers protected assets or levels.
- Avoid hard-coded scene lookups in gameplay features; use exported NodePaths or signals.
- New gameplay systems must subscribe to EventBus or use explicit references.
- Save data must be versioned and recoverable.
