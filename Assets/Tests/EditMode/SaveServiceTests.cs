using System;
using System.IO;
using NUnit.Framework;
using SubwayNexus.Save;

namespace SubwayNexus.Tests
{
    public sealed class SaveServiceTests
    {
        private string directory;

        [SetUp]
        public void SetUp()
        {
            directory = Path.Combine(Path.GetTempPath(), "SubwayNexusTests", Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(directory);
        }

        [TearDown]
        public void TearDown()
        {
            if (Directory.Exists(directory)) Directory.Delete(directory, true);
        }

        [Test]
        public void LoadRecoversLastKnownGoodBackupWhenPrimaryIsCorrupt()
        {
            var writer = new SaveService(directory);
            Assert.IsTrue(writer.Load());
            writer.Current.totalCoins = 10;
            Assert.IsTrue(writer.Save());
            writer.Current.totalCoins = 25;
            Assert.IsTrue(writer.Save());

            string primary = Path.Combine(directory, "subway_nexus_save.json");
            File.WriteAllText(primary, "{ invalid json");

            var reader = new SaveService(directory);
            Assert.IsTrue(reader.Load());
            Assert.AreEqual(10, reader.Current.totalCoins);
            StringAssert.Contains("\"totalCoins\": 10", File.ReadAllText(primary));
        }

        [Test]
        public void FirstLoadCreatesAnOfflineSaveFile()
        {
            var service = new SaveService(directory);
            Assert.IsTrue(service.Load());
            Assert.IsTrue(File.Exists(Path.Combine(directory, "subway_nexus_save.json")));
        }
    }
}