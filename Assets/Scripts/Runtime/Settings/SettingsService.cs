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
            Current.graphicsQuality = Mathf.Clamp(level, 0, 3);
            Apply(Current);
            saveService.Save();
        }
    }
}
