using UnityEngine;
using UnityEngine.Rendering;
namespace SubwayNexus.Graphics
{
    public sealed class EnvironmentLightingController : MonoBehaviour
    {
        [SerializeField] private Light sun;
        [SerializeField] private bool animateDayCycle;
        [SerializeField, Min(60f)] private float fullCycleSeconds = 900f;
        [SerializeField] private Gradient sunColor = new Gradient();
        [SerializeField] private AnimationCurve sunIntensity = AnimationCurve.EaseInOut(0f, 0.15f, 1f, 1f);
        [SerializeField] private Color ambientDay = new Color(0.48f, 0.52f, 0.62f);
        [SerializeField] private Color ambientNight = new Color(0.035f, 0.045f, 0.09f);
        [SerializeField] private bool enableFog = true;
        [SerializeField] private Color fogColor = new Color(0.18f, 0.22f, 0.3f);
        [SerializeField, Min(0f)] private float fogDensity = 0.008f;
        [SerializeField, Range(0f, 1f)] private float timeOfDay = 0.32f;

        private void OnEnable() => ApplyLighting();
        private void Update()
        {
            if (!animateDayCycle) return;
            timeOfDay = Mathf.Repeat(timeOfDay + Time.deltaTime / Mathf.Max(60f, fullCycleSeconds), 1f);
            ApplyLighting();
        }
        public void SetTimeOfDay(float normalizedTime)
        {
            timeOfDay = Mathf.Repeat(normalizedTime, 1f);
            ApplyLighting();
        }
        private void ApplyLighting()
        {
            float daylight = Mathf.Clamp01(Mathf.Sin(timeOfDay * Mathf.PI));
            if (sun != null)
            {
                sun.transform.rotation = Quaternion.Euler(timeOfDay * 360f - 90f, 25f, 0f);
                sun.color = sunColor.Evaluate(timeOfDay);
                sun.intensity = Mathf.Max(0f, sunIntensity.Evaluate(daylight));
            }
            RenderSettings.ambientMode = AmbientMode.Flat;
            RenderSettings.ambientLight = Color.Lerp(ambientNight, ambientDay, daylight);
            RenderSettings.fog = enableFog;
            RenderSettings.fogMode = FogMode.Exponential;
            RenderSettings.fogColor = fogColor;
            RenderSettings.fogDensity = Mathf.Max(0f, fogDensity);
        }
    }
}