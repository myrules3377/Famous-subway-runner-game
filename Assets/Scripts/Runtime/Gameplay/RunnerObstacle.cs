using UnityEngine;
namespace SubwayNexus.Gameplay {
public enum ObstacleResponse { StopRun,Stumble,Ignore }
public sealed class RunnerObstacle:MonoBehaviour {
[SerializeField] private ObstacleResponse response=ObstacleResponse.Stumble;
[SerializeField,Min(0f)] private float stumbleSpeed=3f;
private bool consumed;
public void OnRunnerCollision(RunnerMovementController runner){
if(consumed||runner==null||response==ObstacleResponse.Ignore)return;
consumed=true;
if(response==ObstacleResponse.StopRun){runner.RegisterImpact(Mathf.Max(2f,stumbleSpeed));runner.SetMovementEnabled(false);}
else runner.ApplyStumble(stumbleSpeed);
}
private void OnEnable(){consumed=false;}
} }