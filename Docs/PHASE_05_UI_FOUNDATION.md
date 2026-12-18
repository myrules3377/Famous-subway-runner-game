# Phase 5 — UI Foundation & Visual Polish

## Product decision
- AI features are explicitly out of scope for this phase and are not to be added.
- No AI API, cloud AI dependency, paid model, or account setup is required.
- The UI-first approach is intentional: screens may show clearly labelled demo values and preview actions before their final economy, progression, rewards, or account logic is connected.
- Existing Phase 1–4 gameplay systems and offline character selection must remain intact while the UI is expanded.

## Visual direction
- Original Subway Nexus identity; do not copy protected Subway Surfers art, characters, logos, levels, or audio.
- Dark premium night-run interface with cyan/electric-blue accents and restrained royal-gold highlights.
- Clear typography hierarchy, readable labels, consistent rounded cards, deliberate spacing, and touch-sized controls.
- The 720 × 1280 portrait design viewport must scale cleanly to Android phone screens without clipping or overlapping.
- Avoid excessive glow, tiny labels, and decoration that competes with gameplay.

## Screen inventory and acceptance
- [x] Home: title, coin/token preview, runner level/XP preview, season/event cards, Play, Garage, graphics quality, navigation.
- [x] Seasons overview: Dubai and Pakistan season entry points.
- [x] Season 01 — Dubai: dedicated preview destination with city, event, mission and progress copy.
- [x] Season 02 — Pakistan: dedicated preview destination with heritage, event, mission and progress copy.
- [x] Missions: daily, collector and season objective preview.
- [x] Rewards: preview entry from missions; demo content only.
- [x] Runner Profile: profile and achievement preview entry points.
- [x] Crew: crew collection preview entry point.
- [x] Character Garage: existing 50-runner 3D vault remains available.
- [x] Settings: audio, display/graphics and control-guide preview destinations.
- [x] Pause: dedicated pause overlay while the run state remains paused.
- [x] Game Over: existing run-ended card and replay action.
- [x] Gameplay HUD: existing distance, score, speed, level and pause controls.
- [ ] Loading screen: custom Subway Nexus branded loading treatment.
- [ ] Canva reference parity: compare every supplied screen against the in-game implementation and refine visual differences.
- [ ] Physical Android review: verify touch targets, safe areas, text size, clipping and visual framing on the target phone.

## Demo-data rules
- Wallet balances, XP progress, season unlocks, mission completion, achievements and rewards are presentation-only unless backed by an existing verified system.
- Never imply a demo value is saved, earned, purchasable or synchronized.
- The Garage's existing local character selection remains real and must not be relabelled as dummy.

## Phase exit gate
Do not mark Phase 5 complete until all listed screens are implemented, navigation has been exercised, the Godot 4.3 validation workflow passes on the latest commit, an Android APK exports successfully, and the supplied Canva references have been checked on a physical phone. CI success alone does not prove device-level visual acceptance.
