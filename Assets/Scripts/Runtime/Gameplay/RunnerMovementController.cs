using System;
using System.Collections;
using UnityEngine;
using SubwayNexus.Input;
namespace SubwayNexus.Gameplay {
[RequireComponent(typeof(CharacterController))]
public sealed class RunnerMovementController:MonoBehaviour {
public event Action<int> LaneChanged;
public event Action Jumped,SlideStarted,SlideEnded,RampLaunched;
public event Action<float> Impacted;
public event Action<bool> MovementEnabledChanged;
public event Action<bool> RailGrindChanged;
[SerializeField] private RunnerTuning tuning;
[SerializeField] private MonoBehaviour inputSource;
[SerializeField] private Animator animator;
[SerializeField] private bool autoRun=true;
private CharacterController controller;
private IRunnerInput runnerInput;
private int lane;
private float verticalVelocity,currentSpeed,baseHeight;
private Vector3 baseCenter;
private Coroutine slideRoutine;
private bool isSliding,isGrinding,movementEnabled=true;
public int CurrentLane=>lane;
public float CurrentSpeed=>currentSpeed;
public bool IsSliding=>isSliding;
public bool IsGrinding=>isGrinding;
public bool MovementEnabled=>movementEnabled;
private static readonly int RunHash=Animator.StringToHash("Run"),JumpHash=Animator.StringToHash("Jump"),SlideHash=Animator.StringToHash("Slide"),GrindHash=Animator.StringToHash("Grind");
private void Awake(){
controller=GetComponent<CharacterController>(); baseHeight=controller.height;baseCenter=controller.center;
runnerInput=inputSource as IRunnerInput;
if(inputSource!=null&&runnerInput==null)Debug.LogError("Input Source must implement IRunnerInput.",this);
currentSpeed=tuning!=null?tuning.forwardSpeed:11f;
}
private void OnEnable(){if(runnerInput!=null)runnerInput.ActionPressed+=OnActionPressed;}
private void OnDisable(){if(runnerInput!=null)runnerInput.ActionPressed-=OnActionPressed;if(slideRoutine!=null)StopCoroutine(slideRoutine);RestoreCapsule();}
private void Update(){
if(!movementEnabled||tuning==null)return;
if(autoRun)currentSpeed=Mathf.MoveTowards(currentSpeed,tuning.maximumSpeed,tuning.speedAcceleration*Time.deltaTime);
float targetX=LaneMath.LaneToLocalX(lane,tuning.laneWidth);
Vector3 local=transform.localPosition;
float x=Mathf.Lerp(local.x,targetX,1f-Mathf.Exp(-tuning.laneChangeSharpness*Time.deltaTime));
if(controller.isGrounded&&verticalVelocity<0f)verticalVelocity=-2f;else verticalVelocity-=tuning.gravity*Time.deltaTime;
float speed=currentSpeed*(isGrinding?tuning.railGrindSpeedMultiplier:1f);
Vector3 motion=new Vector3(x-local.x,verticalVelocity*Time.deltaTime,autoRun?speed*Time.deltaTime:0f);
controller.Move(transform.TransformDirection(motion));UpdateAnimator();
}
public void SetMovementEnabled(bool enabled){if(movementEnabled==enabled)return;movementEnabled=enabled;if(!enabled)verticalVelocity=0f;MovementEnabledChanged?.Invoke(enabled);UpdateAnimator();}
public void SetRailGrinding(bool active){if(isGrinding==active)return;isGrinding=active;RailGrindChanged?.Invoke(active);UpdateAnimator();}
public void LaunchFromRamp(){if(!movementEnabled||tuning==null)return;verticalVelocity=tuning.rampLaunchImpulse;RampLaunched?.Invoke();if(animator!=null)animator.SetTrigger(JumpHash);}
private void OnActionPressed(RunnerAction action){if(!movementEnabled||tuning==null)return;switch(action){case RunnerAction.MoveLeft:ChangeLane(-1);break;case RunnerAction.MoveRight:ChangeLane(1);break;case RunnerAction.Jump:TryJump();break;case RunnerAction.Slide:TrySlide();break;}}
public void ChangeLane(int direction){int next=LaneMath.StepLane(lane,direction);if(next==lane)return;lane=next;LaneChanged?.Invoke(lane);}
public void TryJump(){if(tuning==null||!controller.isGrounded||isSliding||!movementEnabled)return;verticalVelocity=Mathf.Sqrt(2f*tuning.gravity*tuning.jumpHeight);Jumped?.Invoke();if(animator!=null)animator.SetTrigger(JumpHash);}
public void TrySlide(){if(tuning==null||!controller.isGrounded||isSliding||!movementEnabled)return;if(slideRoutine!=null)StopCoroutine(slideRoutine);slideRoutine=StartCoroutine(SlideRoutine());}
private IEnumerator SlideRoutine(){
isSliding=true;controller.height=baseHeight*tuning.slideHeightRatio;
controller.center=new Vector3(baseCenter.x,baseCenter.y-(baseHeight-controller.height)*0.5f,baseCenter.z);
SlideStarted?.Invoke();if(animator!=null)animator.SetBool(SlideHash,true);
yield return new WaitForSeconds(tuning.slideDuration);
RestoreCapsule();isSliding=false;slideRoutine=null;SlideEnded?.Invoke();
}
private void RestoreCapsule(){if(controller==null)return;controller.height=baseHeight;controller.center=baseCenter;isSliding=false;if(animator!=null)animator.SetBool(SlideHash,false);}
private void UpdateAnimator(){if(animator==null)return;animator.SetBool(RunHash,autoRun&&movementEnabled);animator.SetBool(GrindHash,isGrinding);}
private void OnControllerColliderHit(ControllerColliderHit hit){RunnerObstacle obstacle=hit.collider.GetComponentInParent<RunnerObstacle>();if(obstacle!=null)obstacle.OnRunnerCollision(this);}
public void ApplyStumble(float reducedSpeed){float impact=Mathf.Max(0f,reducedSpeed);currentSpeed=Mathf.Max(0f,currentSpeed-impact);RegisterImpact(impact);}
public void RegisterImpact(float strength){Impacted?.Invoke(Mathf.Max(0f,strength));}
} }