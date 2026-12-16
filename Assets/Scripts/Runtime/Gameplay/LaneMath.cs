using UnityEngine;
namespace SubwayNexus.Gameplay {
public static class LaneMath {
public const int LeftLane=-1, CenterLane=0, RightLane=1;
public static int ClampLane(int lane)=>Mathf.Clamp(lane,LeftLane,RightLane);
public static int StepLane(int currentLane,int direction)=>ClampLane(currentLane+Mathf.Clamp(direction,-1,1));
public static float LaneToLocalX(int lane,float laneWidth)=>ClampLane(lane)*Mathf.Max(0f,laneWidth);
} }