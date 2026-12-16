using UnityEngine;
using SubwayNexus.Bootstrap;
namespace SubwayNexus.Graphics
{
    public sealed class GraphicsQualityController : MonoBehaviour
    {
        [SerializeField, Min(30)] private int targetFrameRate = 60;
        [SerializeField] private bool enableAdaptiveQuality = true;
        [SerializeField, Min(0.5f)] private float sampleInterval = 2f;
        [SerializeField, Min(1f)] private float downgradeBelowFps = 42f;
        [SerializeField, Min(1f)] private float upgradeAboveFps = 57f;
        [SerializeField, Min(1)] private int samplesBeforeChange = 3;
        [SerializeField, Range(0, 2)] private int startingQualityTier = 2;
        [SerializeField, Min(5f)] private float lowShadowDistance = 12f;
        [SerializeField, Min(5f)] private float mediumShadowDistance = 25f;
        [SerializeField, Min(5f)] private float highShadowDistance = 45f;
        private float sampleTime, fpsTotal;
        private int sampleCount, lowSamples, highSamples;
        private int activeTier;

        public int ActiveTier => activeTier;

        private void Awake()
        {
            QualitySettings.vSyncCount = 0;
            int savedTier = GameBootstrap.Instance != null && GameBootstrap.Instance.SaveService != null
                ? GameBootstrap.Instance.SaveService.Current.Settings.graphicsQuality
                : startingQualityTier;
            activeTier = Mathf.Min(Mathf.Clamp(savedTier, 0, 2), DetectSafeStartupTier());
            ApplyTier();
        }

        private void Update()
        {
            if (!enableAdaptiveQuality || Time.unscaledDeltaTime <= 0f) return;
            fpsTotal += 1f / Time.unscaledDeltaTime;
            sampleCount++;
            sampleTime += Time.unscaledDeltaTime;
            if (sampleTime < sampleInterval) return;

            float average = fpsTotal / Mathf.Max(1, sampleCount);
            sampleTime = fpsTotal = 0f;
            sampleCount = 0;
            if (average < downgradeBelowFps) { lowSamples++; highSamples = 0; }
            else if (average > upgradeAboveFps) { highSamples++; lowSamples = 0; }
            else { lowSamples = highSamples = 0; }

            if (lowSamples >= samplesBeforeChange) ChangeQuality(-1);
            else if (highSamples >= samplesBeforeChange) ChangeQuality(1);
        }

        private static int DetectSafeStartupTier()
        {
            int memoryMb = SystemInfo.systemMemorySize;
            int gpuMemoryMb = SystemInfo.graphicsMemorySize;
            if (memoryMb > 0 && memoryMb < 3072) return 0;
            if (memoryMb > 0 && memoryMb < 6144) return 1;
            if (gpuMemoryMb > 0 && gpuMemoryMb < 512) return 0;
            if (gpuMemoryMb > 0 && gpuMemoryMb < 1024) return 1;
            return 2;
        }

        public void SetQualityTier(int tier)
        {
            activeTier = Mathf.Min(Mathf.Clamp(tier, 0, 2), DetectSafeStartupTier());
            lowSamples = highSamples = 0;
            sampleTime = fpsTotal = 0f;
            sampleCount = 0;
            ApplyTier();
        }

        private void ChangeQuality(int direction)
        {
            int next = Mathf.Min(Mathf.Clamp(activeTier + direction, 0, 2), DetectSafeStartupTier());
            if (next != activeTier)
            {
                activeTier = next;
                ApplyTier();
                if (GameBootstrap.Instance != null && GameBootstrap.Instance.SaveService != null)
                {
                    GameBootstrap.Instance.SaveService.Current.Settings.graphicsQuality = activeTier;
                    GameBootstrap.Instance.SaveService.Save();
                }
            }
            lowSamples = highSamples = 0;
        }

        private void ApplyTier()
        {
            int availableLevels = QualitySettings.names.Length;
            if (availableLevels > 1)
                QualitySettings.SetQualityLevel(Mathf.Clamp(activeTier, 0, availableLevels - 1), true);

            QualitySettings.shadowDistance = activeTier == 0 ? lowShadowDistance :
                activeTier == 1 ? mediumShadowDistance : highShadowDistance;
            QualitySettings.shadows = activeTier == 0 ? ShadowQuality.Disable : ShadowQuality.HardOnly;
            QualitySettings.shadowResolution = activeTier == 2 ? ShadowResolution.High : ShadowResolution.Medium;
            QualitySettings.lodBias = activeTier == 0 ? 0.65f : activeTier == 1 ? 1f : 1.5f;
            QualitySettings.maximumLODLevel = activeTier == 0 ? 1 : 0;
            QualitySettings.antiAliasing = activeTier == 2 ? 4 : activeTier == 1 ? 2 : 0;
            Application.targetFrameRate = activeTier == 0 ? 30 : Mathf.Max(30, targetFrameRate);
        }
    }
}