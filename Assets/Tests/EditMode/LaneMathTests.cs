using NUnit.Framework;
using SubwayNexus.Gameplay;
namespace SubwayNexus.Tests {
public sealed class LaneMathTests {
[TestCase(-1,-1,-1)][TestCase(0,-1,-1)][TestCase(0,1,1)][TestCase(1,1,1)]
public void StepLane_ClampsToThreeLanes(int current,int direction,int expected){Assert.AreEqual(expected,LaneMath.StepLane(current,direction));}
[Test] public void LaneToLocalX_UsesLaneWidth(){Assert.AreEqual(-2.5f,LaneMath.LaneToLocalX(-1,2.5f),0.001f);Assert.AreEqual(0f,LaneMath.LaneToLocalX(0,2.5f),0.001f);Assert.AreEqual(2.5f,LaneMath.LaneToLocalX(1,2.5f),0.001f);}
[Test] public void LaneToLocalX_NegativeWidthIsSafe(){Assert.AreEqual(0f,LaneMath.LaneToLocalX(1,-2f),0.001f);}
} }