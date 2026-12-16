using NUnit.Framework;
using SubwayNexus.Core;

namespace SubwayNexus.Tests
{
    public sealed class GameStateMachineTests
    {
        [Test]
        public void BootCanEnterMainMenu()
        {
            var machine = new GameStateMachine();
            Assert.IsTrue(machine.TransitionTo(GameState.MainMenu));
            Assert.AreEqual(GameState.MainMenu, machine.Current);
        }

        [Test]
        public void RunningCannotJumpDirectlyToMainMenu()
        {
            var machine = new GameStateMachine();
            machine.TransitionTo(GameState.Loading);
            machine.TransitionTo(GameState.Running);
            Assert.IsFalse(machine.TransitionTo(GameState.MainMenu));
            Assert.AreEqual(GameState.Running, machine.Current);
        }

        [Test]
        public void PausedCanResume()
        {
            var machine = new GameStateMachine();
            machine.TransitionTo(GameState.Loading);
            machine.TransitionTo(GameState.Running);
            machine.TransitionTo(GameState.Paused);
            Assert.IsTrue(machine.TransitionTo(GameState.Running));
        }
    }
}
