using NUnit.Framework;
using SubwayNexus.Save;

namespace SubwayNexus.Tests
{
    public sealed class SaveDataTests
    {
        [Test]
        public void NormalizeRepairsMissingSettingsAndInvalidProgress()
        {
            var data = new SaveData
            {
                totalCoins = -12,
                playerLevel = 0,
                playerExperience = -5,
                bestScore = -1,
                selectedCharacterId = "",
                selectedBoardId = null,
                Settings = null
            };

            data.Normalize();

            Assert.AreEqual(0, data.totalCoins);
            Assert.AreEqual(1, data.playerLevel);
            Assert.AreEqual(0, data.playerExperience);
            Assert.AreEqual(0, data.bestScore);
            Assert.AreEqual("runner_default", data.selectedCharacterId);
            Assert.AreEqual("board_default", data.selectedBoardId);
            Assert.IsNotNull(data.Settings);
        }

        [Test]
        public void SettingsClampValuesToSupportedRanges()
        {
            var settings = new GameSettingsData
            {
                masterVolume = 2f,
                musicVolume = -1f,
                sfxVolume = 0.5f,
                graphicsQuality = 99
            };

            settings.Normalize();

            Assert.AreEqual(1f, settings.masterVolume);
            Assert.AreEqual(0f, settings.musicVolume);
            Assert.AreEqual(0.5f, settings.sfxVolume);
            Assert.AreEqual(2, settings.graphicsQuality);
        }
    }
}
