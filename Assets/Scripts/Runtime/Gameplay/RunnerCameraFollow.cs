using UnityEngine;
namespace SubwayNexus.Gameplay {
[DisallowMultipleComponent]
public sealed class RunnerCameraFollow:MonoBehaviour {
[SerializeField] private Transform target;
[SerializeField] private Vector3 offset=new Vector3(0f,5.2f,-8f);
[SerializeField,Min(0.1f)] private float smoothTime=0.18f;
[SerializeField] private bool lookAtTarget=true;
private Vector3 velocity;
private void LateUpdate(){
if(target==null)return;
Vector3 desired=target.position+target.TransformDirection(offset);
transform.position=Vector3.SmoothDamp(transform.position,desired,ref velocity,smoothTime);
if(lookAtTarget){Vector3 direction=target.position+Vector3.up*1.4f-transform.position;if(direction.sqrMagnitude>0.001f)transform.rotation=Quaternion.Slerp(transform.rotation,Quaternion.LookRotation(direction),1f-Mathf.Exp(-8f*Time.deltaTime));}
}
public void SetTarget(Transform value){target=value;}
} }