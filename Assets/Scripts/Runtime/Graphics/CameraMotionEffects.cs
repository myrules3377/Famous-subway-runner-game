using UnityEngine;
namespace SubwayNexus.Graphics
{
    [RequireComponent(typeof(Camera))]
    public sealed class CameraMotionEffects : MonoBehaviour
    {
        [SerializeField, Range(35f, 100f)] private float baseFieldOfView = 60f;
        [SerializeField, Range(0f, 15f)] private float speedFovBoost = 5f;
        [SerializeField, Range(0f, 10f)] private float impactFovKick = 2f;
        [SerializeField, Min(0.01f)] private float smoothTime = 0.18f;
        private Camera targetCamera;
        private float velocity;
        private void Awake()
        {
            targetCamera = GetComponent<Camera>();
            targetCamera.fieldOfView = baseFieldOfView;
        }
        public void SetSpeed01(float normalizedSpeed)
        {
            float target = baseFieldOfView + speedFovBoost * Mathf.Clamp01(normalizedSpeed);
            targetCamera.fieldOfView = Mathf.SmoothDamp(targetCamera.fieldOfView, target, ref velocity, smoothTime);
        }
        public void AddImpactKick()
        {
            targetCamera.fieldOfView = Mathf.Clamp(targetCamera.fieldOfView + impactFovKick, 35f, 100f);
        }
    }
}