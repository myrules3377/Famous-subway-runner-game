using NUnit.Framework;
using UnityEngine;
using SubwayNexus.Graphics;

namespace SubwayNexus.Tests
{
    public sealed class GraphicsQualityControllerTests
    {
        private GameObject host;
        private int originalQuality;
        private int originalFrameRate;
        private float originalShadowDistance;
        private float originalLodBias;
        private int originalAntiAliasing;
        private int originalMaximumLod;
        private int originalVSync;
        private ShadowQuality originalShadows;
        private ShadowResolution originalShadowResolution;

        [SetUp]
        public void SetUp()
        {
            originalQuality = QualitySettings.GetQualityLevel();
            originalFrameRate = Application.targetFrameRate;
            originalShadowDistance = QualitySettings.shadowDistance;
            originalLodBias = QualitySettings.lodBias;
            originalAntiAliasing = QualitySettings.antiAliasing;
            originalMaximumLod = QualitySettings.maximumLODLevel;
            originalVSync = QualitySettings.vSyncCount;
            originalShadows = QualitySettings.shadows;
            originalShadowResolution = QualitySettings.shadowResolution;
            host = new GameObject("GraphicsQualityControllerTests");
        }

        [TearDown]
        public void TearDown()
        {
            if (host != null) Object.DestroyImmediate(host);
            if (QualitySettings.names.Length > 0)
                QualitySettings.SetQualityLevel(Mathf.Clamp(originalQuality, 0, QualitySettings.names.Length - 1), true);
            QualitySettings.shadowDistance = originalShadowDistance;
            QualitySettings.lodBias = originalLodBias;
            QualitySettings.antiAliasing = originalAntiAliasing;
            QualitySettings.maximumLODLevel = originalMaximumLod;
            QualitySettings.vSyncCount = originalVSync;
            QualitySettings.shadows = originalShadows;
            QualitySettings.shadowResolution = originalShadowResolution;
            Application.targetFrameRate = originalFrameRate;
        }

        [Test]
        public void SetQualityTierClampsAndAppliesAllThreeTiers()
        {
            var controller = host.AddComponent<GraphicsQualityController>();

            controller.SetQualityTier(-5);
            Assert.AreEqual(0, controller.ActiveTier);
            Assert.AreEqual(30, Application.targetFrameRate);
            Assert.AreEqual(0.65f, QualitySettings.lodBias, 0.001f);

            controller.SetQualityTier(1);
            Assert.AreEqual(1, controller.ActiveTier);
            Assert.AreEqual(60, Application.targetFrameRate);
            Assert.AreEqual(1f, QualitySettings.lodBias, 0.001f);

            controller.SetQualityTier(99);
            Assert.AreEqual(2, controller.ActiveTier);
            Assert.AreEqual(1.5f, QualitySettings.lodBias, 0.001f);
        }
    }
}