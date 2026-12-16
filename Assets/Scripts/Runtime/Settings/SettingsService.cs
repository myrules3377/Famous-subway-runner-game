using UnityEngine;
using SubwayNexus.Save;
using SubwayNexus.Graphics;

namespace SubwayNexus.Settings
{
    public sealed class SettingsService
    {
        private readonly SaveService saveService;
        public SettingsService(SaveService saveService) { this.saveService = saveService; }
        public GameSettingsData Current => saveService.Current.Settings;

        public void Apply(GameSettingsData settings)
        {
            if (settings == null) return;
            settings.Normalize();
            AudioListener.volume = settings.masterVolume;

            // Quality level indices depend on the project's configured quality tiers.
            settings.graphicsQuality = Mathf.Clamp(settings.graphicsQuality, 0, 2);
            var graphicsController = Object.FindFirstObjectByType<GraphicsQualityController>();
            if (graphicsController != null)
            {
                graphicsController.SetQualityTier(settings.graphicsQuality);
                settings.graphicsQuality = graphicsController.ActiveTier;
                return;
            }

            var availableLevels = QualitySettings.names.Length;
            if (availableLevels > 0)
                QualitySettings.SetQualityLevel(Mathf.Clamp(settings.graphicsQuality, 0, availableLevels - 1), true);
        }

        public void UpdateMasterVolume(float value)
        {
            Current.masterVolume = Mathf.Clamp01(value);
            Apply(Current);
            saveService.Save();
        }

        public void UpdateGraphicsQuality(int level)
        {
            Current.graphicsQuality = Mathf.Clamp(level, 0, 2);
            Apply(Current);
            saveService.Save();
        }
    }
}
