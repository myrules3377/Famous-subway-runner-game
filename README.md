# SUBWAY NEXUS

An original 3D endless-runner adventure for Android, now being rebuilt in **Godot 4.3 + GDScript**.

## Current engine branch
Use `godot-phase-01-foundation` for the Godot implementation. The previous Unity branches remain untouched.

## Open the project
1. Install Godot 4.3 stable (standard build).
2. Download or clone this repository and switch to `godot-phase-01-foundation`.
3. In Godot Project Manager, import the folder containing `project.godot`.
4. Open and run the project. The current scene is a foundation preview; runner gameplay arrives in later phases.

## Controls (foundation bindings)
- A / Left Arrow: move-left action
- D / Right Arrow: move-right action
- Space: jump action
- S: slide action
- Escape: pause action

These actions are registered for upcoming gameplay systems; Phase 1 does not yet implement runner movement.

## Phase status
See [Phase 1 acceptance criteria](Docs/PHASE_01_ACCEPTANCE.md) and [Godot architecture](Docs/ARCHITECTURE_GODOT.md). Do not treat the phase as complete until its CI validation passes.
