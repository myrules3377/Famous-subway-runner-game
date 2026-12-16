# Phase 01 — Foundation Acceptance

## Repository foundation
- [x] Unity 6.0.58f1 editor version is pinned.
- [x] URP and Input System dependencies are declared.
- [x] Runtime, editor, and test assemblies are separated.
- [x] Bootstrap owns application services and persists across scenes.
- [x] Game state machine validates legal transitions.
- [x] Save data is versioned, normalized, and stored offline.
- [x] Save replacement has a recoverable fallback path.
- [x] Settings are centralized and validated.
- [x] Input is translated into platform-independent runner actions.
- [x] Directional lane input fires on direction changes, not every frame.
- [x] Typed event bus is available for decoupled systems.
- [x] Development diagnostics can be enabled without shipping UI.
- [x] One-command editor setup configures Android and creates/registers the Boot scene.
- [x] Android APK build entry point is included.
- [x] EditMode tests cover state transitions, save normalization, and event messaging.
- [x] GitHub Actions validates required files, package manifests, and assembly definitions.

## Verification scope
The GitHub Actions guard validates repository structure and JSON/project metadata. Unity EditMode execution, Unity C# compilation, Android player build, and on-device profiling must be run by the Unity Editor with Android Build Support installed. These runtime checks are not represented as completed by the repository-only CI guard.
