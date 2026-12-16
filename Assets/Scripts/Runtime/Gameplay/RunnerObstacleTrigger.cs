using UnityEngine;
namespace SubwayNexus.Gameplay {
[RequireComponent(typeof(Collider))]
public sealed class RunnerObstacleTrigger:MonoBehaviour {
[SerializeField] private RunnerObstacle obstacle;
private void Reset(){GetComponent<Collider>().isTrigger=true;obstacle=GetComponent<RunnerObstacle>();}
private void OnTriggerEnter(Collider other){RunnerMovementController runner=other.GetComponentInParent<RunnerMovementController>();if(runner!=null&&obstacle!=null)obstacle.OnRunnerCollision(runner);}
} }