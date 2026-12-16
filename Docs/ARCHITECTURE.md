# Subway Nexus — Foundation Architecture

## Runtime layers
- Bootstrap: creates and owns application-level services.
- Core: explicit game-state transitions and typed event messaging.
- Input: device input is translated into runner actions; gameplay systems consume an interface.
- Save: schema-versioned JSON data is stored in Unity persistent storage; invalid data falls back to safe defaults.
- Settings: validated settings are applied through one service.
- Diagnostics: opt-in FPS and memory overlay for development.
- Editor: Android build entry point and editor-only tooling.
- Tests: EditMode tests cover state-transition invariants.

## Runtime ownership
GameBootstrap is the composition root. It creates GameStateMachine, SaveService, and SettingsService once and persists across scene loads. Gameplay components must consume these services rather than create duplicate global managers.

## State flow
Boot -> MainMenu -> Loading -> Running -> Paused -> Running.
Results can be reached from Running or Paused. Invalid transitions are rejected without mutating state.

## Persistence
Save data is schema-versioned and normalized after loading. Writes use a temporary file and replace the previous save where supported. Save is triggered on application pause and quit. Corrupt data restores safe defaults instead of blocking startup.

## Android direction
Android is the initial target. URP is the render pipeline. Input System is the platform abstraction. Quality levels are configurable; high-end effects must scale rather than being forced on every device.

## Scene setup
Create a scene named Boot, add an empty GameObject named GameBootstrap, attach GameBootstrap, and add the scene to Build Settings. Later phases add gameplay scenes and presentation.


## Gameplay movement layer (Phase 02)
- RunnerMovementController owns lane, forward speed, vertical motion, slide capsule, and special movement state.
- RunnerTuning is a ScriptableObject configuration asset; gameplay values are not scattered through the controller.
- LaneMath is a pure helper for three-lane bounds and local lane positions.
- RunnerObstacle and RunnerObstacleTrigger provide collision-contact and trigger-based obstacle reactions.
- RunnerSpecialZone connects authored rail-grind and ramp trigger volumes to the runner.
- RunnerCameraFollow is a late-update camera rig with configurable smoothing.
- The controller consumes IRunnerInput and does not depend directly on keyboard or touch input devices.
