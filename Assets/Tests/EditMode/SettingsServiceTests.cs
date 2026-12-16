using NUnit.Framework;
using SubwayNexus.Core;

namespace SubwayNexus.Tests
{
    public sealed class GameEventBusTests
    {
        private struct TestMessage { public int Value; }

        [TearDown]
        public void TearDown() { GameEventBus.Reset(); }

        [Test]
        public void PublishNotifiesSubscribers()
        {
            var received = 0;
            GameEventBus.Subscribe<TestMessage>(message => received = message.Value);
            GameEventBus.Publish(new TestMessage { Value = 42 });
            Assert.AreEqual(42, received);
        }

        [Test]
        public void UnsubscribeStopsNotifications()
        {
            var received = 0;
            System.Action<TestMessage> handler = message => received = message.Value;
            GameEventBus.Subscribe(handler);
            GameEventBus.Unsubscribe(handler);
            GameEventBus.Publish(new TestMessage { Value = 9 });
            Assert.AreEqual(0, received);
        }
    }
}
