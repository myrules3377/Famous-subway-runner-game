using UnityEngine;

namespace SubwayNexus.Input
{
    public static class RunnerGestureMath
    {
        public static bool TryClassifySwipe(Vector2 delta, float threshold, out RunnerAction action)
        {
            action = default;
            float safeThreshold = Mathf.Max(1f, threshold);
            if (delta.sqrMagnitude < safeThreshold * safeThreshold) return false;
            if (Mathf.Abs(delta.x) > Mathf.Abs(delta.y))
                action = delta.x < 0f ? RunnerAction.MoveLeft : RunnerAction.MoveRight;
            else
                action = delta.y > 0f ? RunnerAction.Jump : RunnerAction.Slide;
            return true;
        }
    }
}