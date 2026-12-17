# SUBWAY NEXUS

An original 3D endless-runner adventure for Android, built with **Godot 4.3 + GDScript**.

## Current Godot branches
- Phase 1 foundation: `godot-phase-01-foundation`
- Phase 2 movement and parkour: `godot-phase-02-movement-parkour`
- Phase 3 dynamic gameplay director: `godot-phase-03-gameplay-director`

## Phase 3 gameplay
The Gameplay Director measures distance, increases speed and difficulty, creates procedural obstacle waves, guarantees at least one clear lane per wave, removes passed hazards and repositions the track segment for endless running.

## Controls
- Swipe left/right: change lane.
- Swipe up: jump over low barriers.
- Swipe down: slide under overhead gates.
- Keyboard: A/Left, D/Right, Space, S, Escape.

The project uses original primitive geometry and does not include protected Subway Surfers assets.

## Phase 3.5 — Offline Character Garage

- Replaces the unimplemented AI photo-to-3D research feature with an original, fully offline procedural character system.
- Includes 50 selectable runner identities generated from Godot primitive meshes, material palettes, hair styles, outfit accents and accessories.
- Character selection is saved locally in the existing versioned profile.
- No model download, cloud service, paid AI license or third-party character asset is required.
- The selected runner is built locally at runtime and uses a lightweight procedural running animation.
- All characters are original game designs and do not reproduce protected commercial characters.

### Character controls
- Open **Character Garage** from the main menu.
- Scroll through the 50 runners and tap one to select it.
- The selected character is saved on the device and appears in gameplay.
