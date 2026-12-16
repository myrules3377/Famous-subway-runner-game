# SUBWAY NEXUS

A premium, original 3D endless-runner for Android, built with Unity 6 and URP.

## Open and initialize
1. Open the repository folder with **Unity 6.0.58f1**.
2. Let Unity Package Manager resolve the packages in `Packages/manifest.json`.
3. In Unity, run **Subway Nexus → Setup → Initialize Complete Project**.
4. This configures Android player settings, creates and activates the URP pipeline, generates the `Boot` and playable `Runner` scenes with starter PBR materials and post-processing, and registers both scenes in Build Settings.
5. Install Android Build Support (SDK, NDK, and OpenJDK) through Unity Hub.
6. Run **Subway Nexus → Build → Android APK** to create `Builds/Android/SubwayNexus.apk`.

## Foundation architecture
- Bootstrap owns application services and survives scene changes.
- A validated state machine controls application/game flow.
- Device input is translated into runner actions through the Input System.
- Offline player data is stored as schema-versioned JSON with atomic replacement and last-known-good backup recovery.
- Centralized settings apply audio and quality configuration.
- A typed event bus supports decoupled runtime systems.
- Opt-in diagnostics report averaged FPS and allocated memory.
- EditMode tests cover state transitions, save-data normalization, save backup recovery, lane math, mobile swipe classification and graphics quality tiers.

See [Docs/ARCHITECTURE.md](Docs/ARCHITECTURE.md), [Docs/PHASE_01_ACCEPTANCE.md](Docs/PHASE_01_ACCEPTANCE.md), [Docs/PHASE_02_MOVEMENT.md](Docs/PHASE_02_MOVEMENT.md) and [Docs/PHASE_03_GRAPHICS.md](Docs/PHASE_03_GRAPHICS.md).

## Development principles
- Modular systems with clear ownership.
- Offline-first startup and local progress persistence.
- Scalable rendering quality for different Android devices.
- Automated repository structure and configuration checks.
- Original art, characters, audio, and UI; no copied protected game assets.
