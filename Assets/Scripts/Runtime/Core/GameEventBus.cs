using System;
using System.Collections.Generic;

namespace SubwayNexus.Core
{
    public static class GameEventBus
    {
        private static readonly Dictionary<Type, Delegate> Handlers = new Dictionary<Type, Delegate>();

        public static void Subscribe<T>(Action<T> handler)
        {
            if (handler == null) return;
            var type = typeof(T);
            Handlers[type] = Handlers.TryGetValue(type, out var current)
                ? Delegate.Combine(current, handler) : handler;
        }

        public static void Unsubscribe<T>(Action<T> handler)
        {
            if (handler == null || !Handlers.TryGetValue(typeof(T), out var current)) return;
            var updated = Delegate.Remove(current, handler);
            if (updated == null) Handlers.Remove(typeof(T));
            else Handlers[typeof(T)] = updated;
        }

        public static void Publish<T>(T message)
        {
            if (Handlers.TryGetValue(typeof(T), out var handler))
                (handler as Action<T>)?.Invoke(message);
        }

        public static void Reset() { Handlers.Clear(); }
    }
}
