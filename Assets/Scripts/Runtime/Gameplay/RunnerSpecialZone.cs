using UnityEngine;
namespace SubwayNexus.Gameplay {
public enum RunnerZoneType { RailGrind,RampLaunch }
[RequireComponent(typeof(Collider))]
public sealed class RunnerSpecialZone:MonoBehaviour {
[SerializeField] private RunnerZoneType zoneType;
private void Reset(){GetComponent<Collider>().isTrigger=true;}
private void OnTriggerEnter(Collider other){RunnerMovementController runner=other.GetComponentInParent<RunnerMovementController>();if(runner==null)return;if(zoneType==RunnerZoneType.RailGrind)runner.SetRailGrinding(true);else runner.LaunchFromRamp();}
private void OnTriggerExit(Collider other){if(zoneType!=RunnerZoneType.RailGrind)return;RunnerMovementController runner=other.GetComponentInParent<RunnerMovementController>();if(runner!=null)runner.SetRailGrinding(false);}
} }