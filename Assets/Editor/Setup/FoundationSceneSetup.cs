#if UNITY_EDITOR
using System.IO;
using System.Collections.Generic;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using SubwayNexus.Bootstrap;

namespace SubwayNexus.Editor.Setup
{
    public static class FoundationSceneSetup
    {
        private const string SceneDirectory = "Assets/Scenes";
        private const string ScenePath = SceneDirectory + "/Boot.unity";

        [MenuItem("Subway Nexus/Setup/Create Boot Scene")]
        public static void CreateBootScene()
        {
            Directory.CreateDirectory(SceneDirectory);
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var bootstrapObject = new GameObject("GameBootstrap");
            bootstrapObject.AddComponent<GameBootstrap>();
            EditorSceneManager.SaveScene(scene, ScenePath);

            var configuredScenes = new List<EditorBuildSettingsScene>
            {
                new EditorBuildSettingsScene(ScenePath, true)
            };
            foreach (var existingScene in EditorBuildSettings.scenes)
            {
                if (existingScene.path == ScenePath) continue;
                configuredScenes.Add(existingScene);
            }
            EditorBuildSettings.scenes = configuredScenes.ToArray();
            AssetDatabase.SaveAssets();
            Debug.Log("Subway Nexus Boot scene created and added to Build Settings.");
        }
    }
}
#endif
