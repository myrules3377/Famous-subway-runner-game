# SUBWAY NEXUS

A premium, original 3D endless-runner for Android. The project is built with Unity 6, URP package foundations, and the Unity Input System.

## Project setup
1. Open this repository with Unity 6.0.58f1.
2. Allow Unity Package Manager to resolve Packages/manifest.json.
3. In the Unity Editor, run **Subway Nexus → Setup → Create Boot Scene**.
4. The setup command creates Assets/Scenes/Boot.unity and registers it in Build Settings.
5. Use **Subway Nexus → Build → Android APK** to create Builds/Android/SubwayNexus.apk after Android Build Support is installed.

## Architecture
See Docs/ARCHITECTURE.md for runtime ownership, state flow, persistence, and platform direction. Phase acceptance criteria are recorded in Docs/PHASE_01_ACCEPTANCE.md.

## Development principles
- Build features as modular systems with clear ownership.
- Keep gameplay independent from device-specific input.
- Persist player progress locally and support offline startup.
- Validate state transitions and save data.
- Scale rendering quality to the Android device.
- Use original art, characters, audio, and UI; do not copy protected game assets.
