using UnityEngine;
using SubwayNexus.Bootstrap;
using SubwayNexus.Core;
using SubwayNexus.Input;

namespace SubwayNexus.Gameplay
{
    [DisallowMultipleComponent]
    public sealed class RunnerPauseController : MonoBehaviour
    {
        private IRunnerInput runnerInput;
        private GameStateMachine stateMachine;

        private void Awake()
        {
            runnerInput = GetComponent<IRunnerInput>();
            if (GameBootstrap.Instance != null)
                stateMachine = GameBootstrap.Instance.StateMachine;
        }

        private void OnEnable()
        {
            if (runnerInput != null) runnerInput.ActionPressed += OnActionPressed;
        }

        private void OnDisable()
        {
            if (runnerInput != null) runnerInput.ActionPressed -= OnActionPressed;
            Time.timeScale = 1f;
        }

        private void OnActionPressed(RunnerAction action)
        {
            if (action != RunnerAction.Pause || stateMachine == null) return;
            if (stateMachine.Current == GameState.Running && stateMachine.TransitionTo(GameState.Paused))
                Time.timeScale = 0f;
            else if (stateMachine.Current == GameState.Paused && stateMachine.TransitionTo(GameState.Running))
                Time.timeScale = 1f;
        }
    }
}