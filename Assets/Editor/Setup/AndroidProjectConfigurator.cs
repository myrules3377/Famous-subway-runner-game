#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.Build;
using UnityEngine;

namespace SubwayNexus.Editor.Setup
{
    public static class AndroidProjectConfigurator
    {
        [MenuItem("Subway Nexus/Setup/Configure Android Project")]
        public static void ConfigureAndroidProject()
        {
            PlayerSettings.companyName = "Subway Nexus Studio";
            PlayerSettings.productName = "Subway Nexus";
            PlayerSettings.applicationIdentifier = "com.subwaynexus.runner";
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.Portrait;
            PlayerSettings.colorSpace = ColorSpace.Linear;
            PlayerSettings.runInBackground = false;
            PlayerSettings.stripEngineCode = true;
            PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64 | AndroidArchitecture.ARMv7;
            PlayerSettings.SetApiCompatibilityLevel(NamedBuildTarget.Android, ApiCompatibilityLevel.NET_Standard);

            EditorUserBuildSettings.androidBuildType = AndroidBuildType.Release;
            EditorUserBuildSettings.buildAppBundle = false;
            Debug.Log("Subway Nexus Android baseline configured: portrait, Linear color, IL2CPP, API 26+, ARM64/ARMv7.");
        }
    }
}
#endif
