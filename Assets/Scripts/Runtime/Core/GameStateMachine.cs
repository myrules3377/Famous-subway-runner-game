using System;
using System.Collections.Generic;

namespace SubwayNexus.Core
{
    public sealed class GameStateMachine
    {
        private static readonly IReadOnlyDictionary<GameState, GameState[]> Allowed =
            new Dictionary<GameState, GameState[]>
            {
                { GameState.Boot, new[] { GameState.MainMenu, GameState.Loading } },
                { GameState.MainMenu, new[] { GameState.Loading } },
                { GameState.Loading, new[] { GameState.Running, GameState.MainMenu } },
                { GameState.Running, new[] { GameState.Paused, GameState.Results } },
                { GameState.Paused, new[] { GameState.Running, GameState.MainMenu, GameState.Results } },
                { GameState.Results, new[] { GameState.MainMenu, GameState.Loading } }
            };

        public GameState Current { get; private set; } = GameState.Boot;
        public event Action<GameState, GameState> StateChanged;
        public bool CanTransitionTo(GameState next) =>
            Allowed.TryGetValue(Current, out var allowed) && Array.IndexOf(allowed, next) >= 0;

        public bool TransitionTo(GameState next)
        {
            if (next == Current) return true;
            if (!CanTransitionTo(next)) return false;
            var previous = Current;
            Current = next;
            StateChanged?.Invoke(previous, next);
            return true;
        }
    }
}
