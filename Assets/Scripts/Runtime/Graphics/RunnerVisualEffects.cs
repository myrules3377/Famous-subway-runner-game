using UnityEngine;
namespace SubwayNexus.Graphics
{
    public sealed class RunnerVisualEffects : MonoBehaviour
    {
        [SerializeField] private ParticleSystem runDust, jumpBurst, slideSparks, railSparks, impactBurst;
        [SerializeField, Min(0f)] private float minimumImpactSpeed = 2f;
        public void SetRunning(bool active) => SetEmission(runDust, active);
        public void PlayJump() => Play(jumpBurst);
        public void SetSliding(bool active) => SetEmission(slideSparks, active);
        public void SetRailGrinding(bool active) => SetEmission(railSparks, active);
        public void PlayImpact(float impactSpeed) { if (impactSpeed >= minimumImpactSpeed) Play(impactBurst); }
        private static void SetEmission(ParticleSystem effect, bool active)
        {
            if (effect == null) return;
            if (active && !effect.isPlaying) effect.Play();
            else if (!active && effect.isPlaying) effect.Stop(true, ParticleSystemStopBehavior.StopEmitting);
        }
        private static void Play(ParticleSystem effect) { if (effect != null) effect.Play(true); }
    }
}