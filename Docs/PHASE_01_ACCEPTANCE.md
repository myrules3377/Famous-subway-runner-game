# Phase 01 — Foundation Acceptance

- [x] Unity project manifest and editor version are pinned.
- [x] URP and Input System dependencies are declared.
- [x] Runtime, editor, and test assemblies are separated.
- [x] Bootstrap owns application services and persists across scenes.
- [x] Game state machine validates legal transitions.
- [x] Save data is versioned, normalized, and stored offline.
- [x] Settings are centralized and validated.
- [x] Input is translated into platform-independent runner actions.
- [x] Directional lane input fires on direction changes, not every frame.
- [x] Typed event bus is available for decoupled systems.
- [x] Development diagnostics can be enabled without shipping UI.
- [x] Editor setup command creates and registers the Boot scene.
- [x] Android APK build entry point is included.
- [x] EditMode state-machine tests are included.
- [x] GitHub Actions validates project structure and JSON manifests.

## Verification boundary
The repository guard validates required files and JSON manifests. Unity EditMode tests and an Android player build must be executed by the Unity Editor with Android Build Support installed.
