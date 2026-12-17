# Phase 3.5 — AI Photo-to-Runner foundation

## Product goal
A player chooses a normal, fully clothed personal photo. The game downloads a licensed model package when internet is available, stores it locally, and performs inference on the player's Android device. Player photos must not be uploaded to an AI service.

## Current implementation
- Added an AI model service with manifest checking, HTTPS-only package download, SHA-256 integrity verification, and explicit license/runtime gates.
- Added a model manifest that is intentionally marked `research`; it cannot trigger a download.
- Added automated tests proving unverified licenses and insecure URLs are rejected.
- The game remains playable when offline or when the AI package is unavailable.

## Important engineering gate
No currently verified model/runtime pair has been approved for Android integration. TripoSR's published implementation uses Python/PyTorch and its documented default inference uses about 6 GB VRAM, so it is not treated as an Android-ready plugin. Human-specific model candidates with non-commercial terms are not acceptable for this commercial game. We will not ship model weights until their exact license and Android runtime are verified.

The downloader is infrastructure only; it does not claim to generate a 3D human yet. A Godot Android inference adapter, photo picker, human mesh reconstruction, rigging/retargeting, and GLB import are still required before the feature can be called complete.

## Privacy
- Photos are selected locally and must remain on-device.
- No photo upload endpoint or AI API is configured.
- Do not persist the source photo longer than the player-requested workflow.
- Add a clear delete-my-photo/output action before release.

## Canva visual reference
The approved six-screen immersive direction is here: https://canva.link/57unfd4ghvvgql8
Canva is a visual reference; game runtime scenes and actual 3D environments must be implemented in Godot separately.

## Acceptance
- [x] Manifest cannot enable unverified or non-commercial models.
- [x] HTTPS and SHA-256 package integrity gates exist.
- [ ] Verified commercial-use model weights selected.
- [ ] Android on-device inference adapter implemented and tested.
- [ ] Android photo picker and local image preprocessing.
- [ ] Human mesh output, rigging/animation retargeting, and Godot preview.
- [ ] Physical Android device test, including low-memory behavior.
