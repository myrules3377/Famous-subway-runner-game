# Android APK builds

Subway Nexus produces a **debug APK for device testing** through GitHub Actions.

## Automatic builds

Every push to a `godot-phase-*` branch runs the Android APK workflow after project validation is committed. The workflow uses Godot 4.3, its matching Android export templates, Java 17, and Android SDK platform/build tools 34.

## Download on Android

1. Open the repository's **Actions** tab.
2. Open the latest **Subway Nexus Android APK** run for the branch you want to test.
3. Scroll to **Artifacts** and download `Subway-Nexus-Android-debug-APK`.
4. Extract the ZIP and install `SubwayNexus-debug.apk` on your Android phone. Android may ask you to allow installation from the browser/file manager you used.

## Important

- This is a debug/testing APK, not a Play Store release.
- The CI creates a temporary debug signing key. A later build may not update-install over an APK signed by a different CI key; uninstall the older test build first if Android reports a signature conflict.
- The artifact is retained by GitHub Actions for 14 days.
- CI export success proves that an APK was produced; it does not replace real-device testing.
- No release signing password or private keystore is stored in this repository.
