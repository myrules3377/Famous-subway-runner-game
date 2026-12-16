#if UNITY_EDITOR
using UnityEditor;

namespace SubwayNexus.Editor.Setup
{
    public static class ProjectInitializer
    {
        [MenuItem("Subway Nexus/Setup/Initialize Complete Project")]
        public static void InitializeCompleteProject()
        {
            AndroidProjectConfigurator.ConfigureAndroidProject();
            FoundationSceneSetup.CreateBootScene();
            RunnerSceneSetup.CreatePlayableRunnerScene();
        }
    }
}
#endif
