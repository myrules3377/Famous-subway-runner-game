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
        [SerializeField, Min(0.01f)] private float impactReturnTime = 0.28f;
        private Camera targetCamera;
        private float fovVelocity;
        private float impactOffset;
        private float impactVelocity;

        private void Awake()
        {
            targetCamera = GetComponent<Camera>();
            targetCamera.fieldOfView = baseFieldOfView;
        }

        private void Update()
        {
            impactOffset = Mathf.SmoothDamp(impactOffset, 0f, ref impactVelocity, impactReturnTime);
        }

        public void SetSpeed01(float normalizedSpeed)
        {
            if (targetCamera == null) return;
            float target = baseFieldOfView + speedFovBoost * Mathf.Clamp01(normalizedSpeed) + impactOffset;
            targetCamera.fieldOfView = Mathf.SmoothDamp(targetCamera.fieldOfView,
                Mathf.Clamp(target, 35f, 100f), ref fovVelocity, smoothTime);
        }

        public void AddImpactKick()
        {
            impactOffset = Mathf.Clamp(impactOffset + impactFovKick, 0f, impactFovKick * 2f);
        }
    }
}