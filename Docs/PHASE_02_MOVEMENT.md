# Phase 02 — Player & Advanced Movement

## Implemented
- Three-lane movement with clamped lane changes and eased lateral motion.
- Auto-run acceleration and configurable speed cap.
- Grounded jump using height and gravity tuning.
- Timed slide that changes and restores the CharacterController capsule.
- Rail-grind state and configurable speed multiplier.
- Ramp launch impulse.
- Obstacle responses: stop run, stumble, or ignore.
- Optional Animator parameters: Run (bool), Jump (trigger), Slide (bool), Grind (bool).
- Smooth follow camera with configurable offset and look-at behavior.
- Input remains device-independent through IRunnerInput.

## Unity scene wiring
1. Create a RunnerTuning asset from Assets > Create > Subway Nexus > Runner Tuning.
2. Add CharacterController and RunnerMovementController to the player root.
3. Assign tuning and the GameInput component to Input Source.
4. Add RunnerCameraFollow to the camera and assign the player root.
5. Add colliders and RunnerObstacle to obstacle objects.
6. Call SetRailGrinding(true/false) from rail entry/exit triggers.
7. Call LaunchFromRamp() from a ramp trigger.

Player forward is local +Z and lane movement is local X. Track lane spacing must match RunnerTuning.laneWidth. The runner controller uses collision contacts; trigger-only obstacles need a relay component. Rail/ramp trigger volumes are scene integration points.

## Verification boundary
Repository checks do not prove Unity compilation, physics feel, Animator setup, or Android performance. Those require Unity Editor and device testing and are not claimed as passed.