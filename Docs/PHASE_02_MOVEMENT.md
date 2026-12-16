# Phase 02 — Player & Advanced Movement

## Included systems
- Three-lane movement with clamped lane changes and eased lateral motion.
- Auto-run acceleration and configurable speed cap.
- Grounded jump using height-based launch velocity and gravity.
- Timed slide with CharacterController capsule resizing and reliable restoration.
- Rail-grind state and configurable speed multiplier.
- Ramp launch impulse.
- Obstacle responses: stop run, stumble, or ignore.
- Optional Animator parameters: Run (bool), Jump (trigger), Slide (bool), Grind (bool).
- Smooth follow camera with configurable offset and look-at behavior.
- Device-independent input through IRunnerInput (keyboard, gamepad and Android touchscreen).

## Mobile controls
- Swipe left/right to change lanes.
- Swipe up to jump.
- Swipe down to slide.
- A configurable pixel threshold rejects small accidental touches.
- Keyboard and gamepad controls remain available for editor testing.

## One-command playable scene setup
Use **Subway Nexus > Setup > Initialize Complete Project** to configure Android, create/register the Boot scene, generate the Runner scene and register it in Build Settings. The Runner scene includes:
- Assets/Scenes/Runner.unity
- Assets/Settings/RunnerTuning.asset
- Game bootstrap, three-lane player, CharacterController, GameInput, pause/resume controller and follow camera
- Track, metallic rail examples, obstacle examples, rail-grind zone and ramp-launch zone
- Graphics quality, environment lighting, particle feedback and camera effects integration

The generated Runner scene is a functional greybox integration scene, not the final multi-city game world or final character art.

## Input mapping
- A / Left Arrow / Gamepad left stick: move left or right.
- Space / Gamepad south button: jump.
- Left Ctrl / Gamepad east button: slide.
- Escape / Gamepad start: pause/resume state transition and time-scale control.
- Android touchscreen swipes: left/right lane change, up jump, down slide.

## Scene and movement conventions
Player forward is local +Z and lane movement is local X. Track lane spacing must match RunnerTuning.laneWidth. The runner root needs a CharacterController. Obstacles use trigger colliders with RunnerObstacleTrigger; rail and ramp volumes use RunnerSpecialZone. Optional Animator parameters are only written when an Animator is assigned.

## Verification checklist
1. Open the project in Unity 6.0.58f1 and allow package import to finish.
2. Run **Subway Nexus > Setup > Initialize Complete Project**.
3. Open Runner.unity and enter Play mode.
4. Verify lane boundaries, jump landing, slide capsule restoration, rail entry/exit, ramp launch, obstacle responses, camera follow and pause/resume behavior (state transition and time scale).
5. Verify Android touchscreen swipes and confirm short touches do not trigger actions.
6. Run all EditMode tests.
7. Build an Android development APK and test on a physical Android device.

The repository guard validates source presence, JSON, metadata and selected movement contracts. It does not substitute for Unity compilation, EditMode execution, Android build or device testing.
