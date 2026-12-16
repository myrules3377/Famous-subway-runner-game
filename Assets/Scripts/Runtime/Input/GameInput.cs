using System;
using UnityEngine;
using UnityEngine.InputSystem;

namespace SubwayNexus.Input
{
    public enum RunnerAction { MoveLeft, MoveRight, Jump, Slide, Pause }

    public interface IRunnerInput
    {
        event Action<RunnerAction> ActionPressed;
        Vector2 MoveAxis { get; }
    }

    public sealed class GameInput : MonoBehaviour, IRunnerInput
    {
        public event Action<RunnerAction> ActionPressed;
        public Vector2 MoveAxis { get; private set; }

        private InputActionMap actionMap;
        private InputAction move;
        private InputAction jump;
        private InputAction slide;
        private InputAction pause;
        private int lastHorizontalDirection;
        [SerializeField, Min(20f)] private float swipeThresholdPixels = 64f;
        private Vector2 touchStartPosition;
        private bool trackingTouch;

        private void Awake()
        {
            actionMap = new InputActionMap("Runner");
            move = actionMap.AddAction("Move", InputActionType.Value, expectedControlType: "Vector2");
            move.AddCompositeBinding("2DVector")
                .With("Up", "<Keyboard>/w")
                .With("Down", "<Keyboard>/s")
                .With("Left", "<Keyboard>/a")
                .With("Right", "<Keyboard>/d");
            move.AddCompositeBinding("2DVector")
                .With("Up", "<Keyboard>/upArrow")
                .With("Down", "<Keyboard>/downArrow")
                .With("Left", "<Keyboard>/leftArrow")
                .With("Right", "<Keyboard>/rightArrow");
            move.AddBinding("<Gamepad>/leftStick");

            jump = actionMap.AddAction("Jump", InputActionType.Button);
            jump.AddBinding("<Keyboard>/space");
            jump.AddBinding("<Gamepad>/buttonSouth");
            slide = actionMap.AddAction("Slide", InputActionType.Button);
            slide.AddBinding("<Keyboard>/leftCtrl");
            slide.AddBinding("<Gamepad>/buttonEast");
            pause = actionMap.AddAction("Pause", InputActionType.Button);
            pause.AddBinding("<Keyboard>/escape");
            pause.AddBinding("<Gamepad>/start");

            move.performed += context => MoveAxis = context.ReadValue<Vector2>();
            move.canceled += _ => MoveAxis = Vector2.zero;
            jump.performed += _ => ActionPressed?.Invoke(RunnerAction.Jump);
            slide.performed += _ => ActionPressed?.Invoke(RunnerAction.Slide);
            pause.performed += _ => ActionPressed?.Invoke(RunnerAction.Pause);
        }

        private void OnEnable() { actionMap?.Enable(); }

        private void OnDisable()
        {
            actionMap?.Disable();
            MoveAxis = Vector2.zero;
            lastHorizontalDirection = 0;
            trackingTouch = false;
        }

        private void Update()
        {
            ProcessTouchGestures();
            if (move == null) return;
            int direction = MoveAxis.x < -0.5f ? -1 : MoveAxis.x > 0.5f ? 1 : 0;
            if (direction != 0 && direction != lastHorizontalDirection)
                ActionPressed?.Invoke(direction < 0 ? RunnerAction.MoveLeft : RunnerAction.MoveRight);
            lastHorizontalDirection = direction;
        }

        private void ProcessTouchGestures()
        {
            var screen = Touchscreen.current;
            if (screen == null) return;
            var touch = screen.primaryTouch;
            if (touch.press.wasPressedThisFrame)
            {
                touchStartPosition = touch.position.ReadValue();
                trackingTouch = true;
                return;
            }
            if (!trackingTouch) return;
            if (touch.press.isPressed)
            {
                Vector2 current = touch.position.ReadValue();
                Vector2 delta = current - touchStartPosition;
                if (delta.sqrMagnitude >= swipeThresholdPixels * swipeThresholdPixels)
                {
                    if (Mathf.Abs(delta.x) > Mathf.Abs(delta.y))
                        ActionPressed?.Invoke(delta.x < 0f ? RunnerAction.MoveLeft : RunnerAction.MoveRight);
                    else
                        ActionPressed?.Invoke(delta.y > 0f ? RunnerAction.Jump : RunnerAction.Slide);
                    trackingTouch = false;
                }
            }
            if (touch.press.wasReleasedThisFrame) trackingTouch = false;
        }

        private void OnDestroy() { actionMap?.Dispose(); }
    }
}
