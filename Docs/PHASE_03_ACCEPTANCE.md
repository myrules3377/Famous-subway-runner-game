# Phase 3 — Dynamic Gameplay Director

## Implemented
- Distance-driven score and live HUD stats.
- Progressive run speed with a hard maximum.
- Difficulty levels that rise at measured distance milestones.
- Procedural obstacle waves using barrier (jump) and overhead gate (slide) types.
- Every generated wave leaves at least one of three lanes clear.
- Spawn spacing tightens gradually but never falls below the configured fairness minimum.
- Spawned hazard cleanup after the player passes.
- Endless track segment repositioning.
- Restart resets score, distance, speed, difficulty and generated hazards.
- Deterministic random seed hook for reproducible automated checks.

## Acceptance
- [x] Godot 4.3 import and script parsing.
- [x] Phase 1 foundation regression tests.
- [x] Phase 2 movement and collision regression tests.
- [x] Phase 3 director tests (seed reproducibility, 200 fair patterns, scoring, speed ramp, difficulty, pause/resume, track recycling, spawning and restart cleanup).
- [x] 3D scene boot with software OpenGL.
- Android physical-device playtest is reserved for Phase 12 release validation.

## Tuning defaults
- Base speed: 12 m/s; maximum: 22 m/s.
- Speed step: +0.75 m/s every 100m.
- Difficulty: +1 level every 150m.
- Wave spacing: starts at 34m, decreases with difficulty to a 22m floor.

## CI evidence
Successful Godot 4.3 validation run: https://github.com/myrules3377/Famous-subway-runner-game/actions/runs/50134898941
