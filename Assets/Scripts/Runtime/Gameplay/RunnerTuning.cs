using UnityEngine;
namespace SubwayNexus.Gameplay {
[CreateAssetMenu(menuName="Subway Nexus/Runner Tuning",fileName="RunnerTuning")]
public sealed class RunnerTuning : ScriptableObject {
[Header("Forward motion"),Min(1f)] public float forwardSpeed=11f;
[Min(0f)] public float speedAcceleration=0.12f;
[Min(1f)] public float maximumSpeed=18f;
[Header("Lane movement"),Min(0.1f)] public float laneWidth=2.6f;
[Min(0.1f)] public float laneChangeSharpness=14f;
[Header("Jump and gravity"),Min(0.1f)] public float jumpHeight=2.2f;
[Min(0.1f)] public float gravity=24f;
[Header("Slide"),Min(0.1f)] public float slideDuration=0.85f;
[Range(0.2f,1f)] public float slideHeightRatio=0.48f;
[Header("Special movement"),Min(1f)] public float railGrindSpeedMultiplier=1.12f;
[Min(0f)] public float rampLaunchImpulse=8f;
} }