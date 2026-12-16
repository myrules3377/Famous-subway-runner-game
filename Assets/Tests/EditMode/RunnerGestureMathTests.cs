using NUnit.Framework;
using UnityEngine;
using SubwayNexus.Input;

namespace SubwayNexus.Tests
{
    public sealed class RunnerGestureMathTests
    {
        [TestCase(-100f, 10f, RunnerAction.MoveLeft)]
        [TestCase(100f, 10f, RunnerAction.MoveRight)]
        [TestCase(10f, 100f, RunnerAction.Jump)]
        [TestCase(10f, -100f, RunnerAction.Slide)]
        public void ClassifiesDominantSwipeDirection(float x, float y, RunnerAction expected)
        {
            Assert.IsTrue(RunnerGestureMath.TryClassifySwipe(new Vector2(x, y), 60f, out var actual));
            Assert.AreEqual(expected, actual);
        }

        [Test]
        public void RejectsSwipeBelowThreshold()
        {
            Assert.IsFalse(RunnerGestureMath.TryClassifySwipe(new Vector2(20f, 15f), 60f, out _));
        }

        [Test]
        public void UsesMinimumSafeThreshold()
        {
            Assert.IsFalse(RunnerGestureMath.TryClassifySwipe(new Vector2(0.5f, 0.5f), 0f, out _));
        }
    }
}