# Phase 1 — Godot Foundation Acceptance

## Scope
1. Godot 4 project configuration and a valid main scene.
2. Runtime bootstrap and clean separation of core/services/scenes.
3. Central game-state machine with guarded transitions.
4. Typed event bus for cross-system communication.
5. Versioned local profile save with temporary file and backup recovery.
6. Persistent settings with defaults and value clamping.
7. Baseline keyboard actions and portrait Android-friendly viewport/renderer configuration.
8. Headless CI import/parse, smoke tests and scene boot check.
9. Architecture documentation and generated-file exclusions.

## Acceptance checks
- [x] Godot 4.3 headless editor import succeeds.
- [x] All autoloads initialize.
- [x] State transition tests pass.
- [x] Profile save/load round-trip and backup recovery tests pass.
- [x] Settings save/load and volume clamp tests pass.
- [x] Boot scene and required mesh resources load successfully.
- [x] 3D boot scene runs under the CI software OpenGL display smoke test.

## Separate release gate
Android export presets, export templates, APK export, and physical-device testing belong to the later Android release phase. They are not claimed as complete by this foundation phase.

## Verification honesty
A successful GitHub commit is not an engine test. Phase 1 is complete only after the latest Godot validation workflow passes. Android APK export and physical-device checks remain separate release gates.
