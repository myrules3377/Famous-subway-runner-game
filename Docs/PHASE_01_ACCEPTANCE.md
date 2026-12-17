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
- [ ] Godot 4.3 headless editor import succeeds.
- [ ] All autoloads initialize.
- [ ] State transition tests pass.
- [ ] Profile save/load round-trip passes.
- [ ] Settings save/load and clamp behavior pass.
- [ ] Boot scene starts without script/resource errors.
- [ ] Android export preset and export templates are configured before claiming an APK.

## Verification honesty
A successful GitHub commit is not an engine test. Phase 1 is complete only after the Godot validation workflow passes. Android APK export and physical-device checks are separate release gates.
