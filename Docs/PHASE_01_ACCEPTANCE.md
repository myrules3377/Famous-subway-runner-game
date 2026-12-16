# Phase 01 — Foundation Acceptance

## Repository foundation
- [x] Unity 6.0.58f1 editor version is pinned.
- [x] URP, Input System and Unity Test Framework dependencies are declared.
- [x] Runtime, editor and EditMode test assemblies are separated.
- [x] Bootstrap owns application services and persists across scenes without duplicate singleton ownership.
- [x] Game state machine validates legal transitions and publishes state changes.
- [x] Save data is versioned, normalized, and stored offline.
- [x] Save writes use a temporary file and recover from a known-good backup after interrupted replacement.
- [x] Settings are centralized, normalized and safely applied.
- [x] Device input is translated into platform-independent runner actions.
- [x] Directional lane input fires on direction changes, not every frame.
- [x] Typed event bus is available for decoupled systems.
- [x] Development diagnostics can be enabled without shipping UI.
- [x] One-command editor setup configures Android, enables the Input System, creates Boot and playable Runner scenes, and registers both in Build Settings.
- [x] Android APK build entry point is included.
- [x] EditMode tests cover state transitions, save normalization and backup recovery, event messaging, lane math, touch gesture classification and graphics quality tiers.
- [x] GitHub Actions validates required files, package manifests, assembly definitions and selected source contracts.

## Verification scope
The GitHub Actions guard validates repository structure, JSON/project metadata, required URP/Input System assembly references and selected source contracts. Unity C# compilation, actual EditMode test execution, generated-scene inspection, Android player build and physical-device testing require Unity 6.0.58f1 with Android Build Support. Those checks must not be reported as passed until they have actually run.
