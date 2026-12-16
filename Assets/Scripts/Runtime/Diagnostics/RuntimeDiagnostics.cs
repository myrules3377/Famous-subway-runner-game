using UnityEngine;
using UnityEngine.Profiling;

namespace SubwayNexus.Diagnostics
{
    public sealed class RuntimeDiagnostics : MonoBehaviour
    {
        [SerializeField] private bool showOverlay;
        [SerializeField, Min(0.1f)] private float refreshInterval = 0.5f;
        private float elapsed;
        private int frameCount;
        private float displayedFps;

        private void Update()
        {
            elapsed += Time.unscaledDeltaTime;
            frameCount++;
            if (elapsed < refreshInterval) return;
            displayedFps = frameCount / Mathf.Max(elapsed, 0.0001f);
            elapsed = 0f;
            frameCount = 0;
        }

        private void OnGUI()
        {
            if (!showOverlay) return;
            GUI.Label(new Rect(12, 12, 360, 28),
                $"SUBWAY NEXUS | {displayedFps:0} FPS | {Profiler.GetTotalAllocatedMemoryLong() / (1024f * 1024f):0} MB");
        }
    }
}
