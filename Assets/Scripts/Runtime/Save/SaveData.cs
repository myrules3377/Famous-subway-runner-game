using System;
using UnityEngine;

namespace SubwayNexus.Save
{
    [Serializable]
    public sealed class SaveData
    {
        public int schemaVersion = 1;
        public int totalCoins;
        public int playerLevel = 1;
        public int playerExperience;
        public int bestScore;
        public string selectedCharacterId = "runner_default";
        public string selectedBoardId = "board_default";
        public GameSettingsData Settings = new GameSettingsData();

        public void Normalize()
        {
            schemaVersion = Mathf.Max(1, schemaVersion);
            totalCoins = Mathf.Max(0, totalCoins);
            playerLevel = Mathf.Max(1, playerLevel);
            playerExperience = Mathf.Max(0, playerExperience);
            bestScore = Mathf.Max(0, bestScore);
            if (string.IsNullOrWhiteSpace(selectedCharacterId)) selectedCharacterId = "runner_default";
            if (string.IsNullOrWhiteSpace(selectedBoardId)) selectedBoardId = "board_default";
            if (Settings == null) Settings = new GameSettingsData();
            Settings.Normalize();
        }
    }

    [Serializable]
    public sealed class GameSettingsData
    {
        [Range(0f, 1f)] public float masterVolume = 1f;
        [Range(0f, 1f)] public float musicVolume = 0.8f;
        [Range(0f, 1f)] public float sfxVolume = 1f;
        public bool vibrationEnabled = true;
        public bool reducedMotion;
        public int graphicsQuality = 2;

        public void Normalize()
        {
            masterVolume = Mathf.Clamp01(masterVolume);
            musicVolume = Mathf.Clamp01(musicVolume);
            sfxVolume = Mathf.Clamp01(sfxVolume);
            graphicsQuality = Mathf.Clamp(graphicsQuality, 0, 3);
        }
    }
}
