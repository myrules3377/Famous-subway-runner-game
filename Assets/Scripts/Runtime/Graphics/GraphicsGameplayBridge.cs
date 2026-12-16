using UnityEngine;
using SubwayNexus.Gameplay;

namespace SubwayNexus.Graphics
{
    [DisallowMultipleComponent]
    [RequireComponent(typeof(RunnerMovementController))]
    public sealed class GraphicsGameplayBridge : MonoBehaviour
    {
        [SerializeField] private RunnerMovementController movement;
        [SerializeField] private RunnerVisualEffects visualEffects;
        [SerializeField] private CameraMotionEffects cameraEffects;
        [SerializeField, Min(1f)] private float referenceSpeed = 18f;

        private void Awake()
        {
            if (movement == null) movement = GetComponent<RunnerMovementController>();
            if (visualEffects == null) visualEffects = GetComponent<RunnerVisualEffects>();
            if (cameraEffects == null && Camera.main != null)
                cameraEffects = Camera.main.GetComponent<CameraMotionEffects>();
        }

        private void OnEnable()
        {
            if (movement == null) return;
            movement.Jumped += OnJumped;
            movement.SlideStarted += OnSlideStarted;
            movement.SlideEnded += OnSlideEnded;
            movement.RailGrindChanged += OnRailGrindChanged;
            movement.Impacted += OnImpacted;
            movement.MovementEnabledChanged += OnMovementEnabledChanged;
            if (visualEffects != null) visualEffects.SetRunning(movement.MovementEnabled);
        }

        private void OnDisable()
        {
            if (movement != null)
            {
                movement.Jumped -= OnJumped;
                movement.SlideStarted -= OnSlideStarted;
                movement.SlideEnded -= OnSlideEnded;
                movement.RailGrindChanged -= OnRailGrindChanged;
                movement.Impacted -= OnImpacted;
                movement.MovementEnabledChanged -= OnMovementEnabledChanged;
            }
            if (visualEffects != null)
            {
                visualEffects.SetRunning(false);
                visualEffects.SetSliding(false);
                visualEffects.SetRailGrinding(false);
            }
        }

        private void Update()
        {
            if (cameraEffects == null && Camera.main != null)
                cameraEffects = Camera.main.GetComponent<CameraMotionEffects>();
            if (movement == null || cameraEffects == null) return;
            cameraEffects.SetSpeed01(movement.CurrentSpeed / Mathf.Max(1f, referenceSpeed));
        }

        private void OnJumped() => visualEffects?.PlayJump();
        private void OnSlideStarted() => visualEffects?.SetSliding(true);
        private void OnSlideEnded() => visualEffects?.SetSliding(false);
        private void OnRailGrindChanged(bool active) => visualEffects?.SetRailGrinding(active);
        private void OnMovementEnabledChanged(bool enabled) => visualEffects?.SetRunning(enabled);
        private void OnImpacted(float strength)
        {
            visualEffects?.PlayImpact(strength);
            cameraEffects?.AddImpactKick();
        }
    }
}