#if UNITY_EDITOR
using System;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace SubwayNexus.Editor.Build
{
    public static class AndroidBuildProfile
    {
        [MenuItem("Subway Nexus/Build/Android APK")]
        public static void BuildAndroidApk()
        {
            var scenes = EditorBuildSettings.scenes;
            if (scenes == null || scenes.Length == 0)
                throw new InvalidOperationException("Add the boot scene to Build Settings before building.");

            var outputDirectory = System.IO.Path.Combine("Builds", "Android");
            System.IO.Directory.CreateDirectory(outputDirectory);
            var options = new BuildPlayerOptions
            {
                scenes = Array.ConvertAll(scenes, scene => scene.path),
                locationPathName = System.IO.Path.Combine(outputDirectory, "SubwayNexus.apk"),
                target = BuildTarget.Android,
                options = BuildOptions.StrictMode
            };
            EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android);
            var report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded)
                throw new BuildFailedException($"Android build failed: {report.summary.result}");
            Debug.Log($"Subway Nexus Android APK created: {options.locationPathName}");
        }
    }
}
#endif
