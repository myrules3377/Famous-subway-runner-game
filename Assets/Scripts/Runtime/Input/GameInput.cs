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

        private void Awake()
        {
            actionMap = new InputActionMap("Runner");
            move = actionMap.AddAction("Move", InputActionType.Value, expectedControlType: "Vector2");

            // Separate composites avoid duplicate part names while supporting both key layouts.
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
            jump.AddBinding("<Keyboard>/space").AddBinding("<Gamepad>/buttonSouth");
            slide = actionMap.AddAction("Slide", InputActionType.Button);
            slide.AddBinding("<Keyboard>/leftCtrl").AddBinding("<Gamepad>/buttonEast");
            pause = actionMap.AddAction("Pause", InputActionType.Button);
            pause.AddBinding("<Keyboard>/escape").AddBinding("<Gamepad>/start");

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
        }

        private void Update()
        {
            if (move == null) return;
            var direction = MoveAxis.x < -0.5f ? -1 : MoveAxis.x > 0.5f ? 1 : 0;
            if (direction != 0 && direction != lastHorizontalDirection)
                ActionPressed?.Invoke(direction < 0 ? RunnerAction.MoveLeft : RunnerAction.MoveRight);
            lastHorizontalDirection = direction;
        }

        private void OnDestroy() { actionMap?.Dispose(); }
    }
}
