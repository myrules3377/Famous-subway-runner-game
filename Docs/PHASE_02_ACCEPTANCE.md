# Phase 2 — Advanced Movement & Parkour

## Scope
- Three-lane runner movement with smooth lateral interpolation and lane bounds.
- Automatic forward motion while the run state is RUNNING.
- Jump with gravity and floor-aware re-trigger prevention.
- Timed slide with matching collision capsule and visual height adjustment.
- Touch swipe controls: left/right lane changes, upward jump, downward slide.
- Keyboard controls for desktop validation.
- Follow camera, pause/resume, obstacle-hit game-over and restart flow.
- Original primitive training hazards: a low barrier and an overhead gate.
- Automated checks for lane bounds, jump, slide, state transitions and restart.

## Acceptance
- [ ] Godot 4.3 project import and GDScript parse pass.
- [ ] Phase 1 foundation tests pass without regression.
- [ ] Phase 2 movement tests pass in CI.
- [ ] 3D scene boots under software OpenGL.
- [ ] Android touch/device playtest completed before release claims.

## Controls
- Swipe left/right: change lane.
- Swipe up: jump.
- Swipe down: slide.
- Keyboard: A/Left, D/Right, Space, S, Escape.
- Pause button or Escape: pause/resume.
