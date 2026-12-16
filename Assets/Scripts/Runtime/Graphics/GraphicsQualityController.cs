using UnityEngine;
namespace SubwayNexus.Graphics
{
    public sealed class GraphicsQualityController : MonoBehaviour
    {
        [SerializeField, Min(30)] private int targetFrameRate = 60;
        [SerializeField] private bool enableAdaptiveQuality;
        [SerializeField, Min(0.5f)] private float sampleInterval = 2f;
        [SerializeField, Min(1f)] private float downgradeBelowFps = 42f;
        [SerializeField, Min(1f)] private float upgradeAboveFps = 57f;
        [SerializeField, Min(1)] private int samplesBeforeChange = 3;
        [SerializeField] private int startingQualityLevel = -1;
        private float sampleTime, fpsTotal;
        private int sampleCount, lowSamples, highSamples;

        private void Awake()
        {
            Application.targetFrameRate = Mathf.Max(30, targetFrameRate);
            QualitySettings.vSyncCount = 0;
            if (startingQualityLevel >= 0 && QualitySettings.names.Length > 0)
                QualitySettings.SetQualityLevel(Mathf.Clamp(startingQualityLevel, 0, QualitySettings.names.Length - 1), true);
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

        private void ChangeQuality(int direction)
        {
            int count = QualitySettings.names.Length;
            if (count < 2) return;
            int current = QualitySettings.GetQualityLevel();
            int next = Mathf.Clamp(current + direction, 0, count - 1);
            if (next != current) QualitySettings.SetQualityLevel(next, true);
            lowSamples = highSamples = 0;
        }
    }
}