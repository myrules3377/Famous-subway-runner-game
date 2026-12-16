# Phase 02 — Player & Advanced Movement

## Included systems
- Three-lane movement with clamped lane changes and eased lateral motion.
- Auto-run acceleration and configurable speed cap.
- Grounded jump using height-based launch velocity and gravity.
- Timed slide with CharacterController capsule resizing and restoration.
- Rail-grind state and configurable speed multiplier.
- Ramp launch impulse.
- Obstacle responses: stop run, stumble, or ignore.
- Optional Animator parameters: Run (bool), Jump (trigger), Slide (bool), Grind (bool).
- Smooth follow camera with configurable offset and look-at behavior.
- Device-independent input through IRunnerInput (keyboard and gamepad).

## One-click playable scene setup
In Unity Editor, select **Subway Nexus > Setup > Create Playable Runner Scene**.
The editor tool creates:
- Assets/Scenes/Runner.unity
- Assets/Settings/RunnerTuning.asset
- Game bootstrap, three-lane player, CharacterController, GameInput and follow camera
- A simple track, obstacle examples, a rail-grind zone and a ramp-launch zone
- Runner scene entry in Build Settings

This is a functional greybox integration scene for validating movement. It is not the final art pass or the final game level.

## Input mapping
- A / Left Arrow / Gamepad left stick: move left or right.
- Space / Gamepad south button: jump.
- Left Ctrl / Gamepad east button: slide.
- Escape / Gamepad start: pause action event.
- Android touchscreen: swipe left/right to change lanes, swipe up to jump, swipe down to slide. A configurable pixel threshold prevents small accidental movements.

## Scene and movement conventions
Player forward is local +Z and lane movement is local X. Track lane spacing must match RunnerTuning.laneWidth. The runner root needs a CharacterController. Obstacles use trigger colliders with RunnerObstacleTrigger; rail and ramp volumes use RunnerSpecialZone. Optional Animator parameters are only written when an Animator is assigned.

## Verification checklist
1. Open the project in Unity 6.0.58f1 and allow package import to finish.
2. Run the one-click playable scene setup.
3. Open Runner.unity and enter Play mode.
4. Verify lane boundaries, jump landing, slide capsule restoration, rail entry/exit, ramp launch, obstacle responses, camera follow and pause input event wiring.
5. Verify touchscreen swipes on Android (left/right lane changes, up jump, down slide) and confirm short touches do not trigger actions.
6. Run all EditMode tests.
7. Build an Android development APK and test on a physical Android device.

The repository guard validates source presence, JSON, metadata and movement contracts. It does not substitute for Unity compilation, EditMode execution, Android build or device testing.
