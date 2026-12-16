using UnityEngine;
using SubwayNexus.Save;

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
            var availableLevels = QualitySettings.names.Length;
            var maxLevel = Mathf.Max(0, availableLevels - 1);
            settings.graphicsQuality = Mathf.Clamp(settings.graphicsQuality, 0, maxLevel);
            if (availableLevels > 0)
                QualitySettings.SetQualityLevel(settings.graphicsQuality, true);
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
