using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using SubwayNexus.Bootstrap;
using SubwayNexus.Gameplay;
using SubwayNexus.Input;

namespace SubwayNexus.Editor.Setup
{
    public static class RunnerSceneSetup
    {
        private const string ScenePath = "Assets/Scenes/Runner.unity";
        private const string TuningPath = "Assets/Settings/RunnerTuning.asset";

        [MenuItem("Subway Nexus/Setup/Create Playable Runner Scene")]
        public static void CreatePlayableRunnerScene()
        {
            EnsureFolder("Assets/Settings");
            RunnerTuning tuning = AssetDatabase.LoadAssetAtPath<RunnerTuning>(TuningPath);
            if (tuning == null)
            {
                tuning = ScriptableObject.CreateInstance<RunnerTuning>();
                AssetDatabase.CreateAsset(tuning, TuningPath);
            }

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
            GameObject bootstrap = new GameObject("Game Bootstrap");
            bootstrap.AddComponent<GameBootstrap>();

            GameObject track = GameObject.CreatePrimitive(PrimitiveType.Cube);
            track.name = "Subway Track";
            track.transform.position = new Vector3(0f, -0.25f, 45f);
            track.transform.localScale = new Vector3(8f, 0.5f, 100f);
            track.GetComponent<Renderer>().sharedMaterial = CreateMaterial(new Color(0.12f, 0.13f, 0.16f));

            GameObject player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            player.name = "Runner Player";
            player.transform.position = new Vector3(0f, 0f, 0f);
            Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
            CharacterController characterController = player.AddComponent<CharacterController>();
            characterController.height = 2f;
            characterController.radius = 0.42f;
            characterController.center = Vector3.up;
            player.AddComponent<GameInput>();
            RunnerMovementController movement = player.AddComponent<RunnerMovementController>();
            SerializedObject serializedMovement = new SerializedObject(movement);
            serializedMovement.FindProperty("tuning").objectReferenceValue = tuning;
            serializedMovement.FindProperty("inputSource").objectReferenceValue = player.GetComponent<GameInput>();
            serializedMovement.ApplyModifiedPropertiesWithoutUndo();

            GameObject cameraObject = Camera.main != null ? Camera.main.gameObject : new GameObject("Main Camera");
            cameraObject.tag = "MainCamera";
            Camera camera = cameraObject.GetComponent<Camera>();
            if (camera == null) camera = cameraObject.AddComponent<Camera>();
            if (cameraObject.GetComponent<AudioListener>() == null) cameraObject.AddComponent<AudioListener>();
            RunnerCameraFollow follow = cameraObject.GetComponent<RunnerCameraFollow>();
            if (follow == null) follow = cameraObject.AddComponent<RunnerCameraFollow>();
            SerializedObject cameraSettings = new SerializedObject(follow);
            cameraSettings.FindProperty("target").objectReferenceValue = player.transform;
            cameraSettings.ApplyModifiedPropertiesWithoutUndo();
            cameraObject.transform.position = new Vector3(0f, 5.2f, -8f);

            CreateObstacle("Obstacle Left", new Vector3(-2.6f, 0.8f, 18f), ObstacleResponse.Stumble, 3f);
            CreateObstacle("Obstacle Center", new Vector3(0f, 0.8f, 30f), ObstacleResponse.StopRun, 0f);
            CreateObstacle("Obstacle Right", new Vector3(2.6f, 0.8f, 42f), ObstacleResponse.Stumble, 2f);
            CreateZone("Rail Grind Zone", new Vector3(0f, 0.3f, 52f), new Vector3(2f, 1f, 8f), RunnerZoneType.RailGrind);
            CreateZone("Ramp Launch Zone", new Vector3(0f, 0.3f, 68f), new Vector3(3f, 1f, 3f), RunnerZoneType.RampLaunch);

            RenderSettings.ambientLight = new Color(0.35f, 0.37f, 0.42f);
            EditorSceneManager.SaveScene(scene, ScenePath);
            AddSceneToBuildSettings(ScenePath);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            EditorUtility.DisplayDialog("Subway Nexus", "Playable Runner scene created and added to Build Settings.", "OK");
        }

        private static void CreateObstacle(string name, Vector3 position, ObstacleResponse response, float stumbleSpeed)
        {
            GameObject obstacle = GameObject.CreatePrimitive(PrimitiveType.Cube);
            obstacle.name = name;
            obstacle.transform.position = position;
            obstacle.transform.localScale = new Vector3(1.5f, 1.6f, 0.8f);
            obstacle.GetComponent<Renderer>().sharedMaterial = CreateMaterial(new Color(0.72f, 0.2f, 0.12f));
            obstacle.AddComponent<RunnerObstacle>();
            BoxCollider collider = obstacle.GetComponent<BoxCollider>();
            collider.isTrigger = true;
            RunnerObstacleTrigger trigger = obstacle.AddComponent<RunnerObstacleTrigger>();
            SerializedObject settings = new SerializedObject(obstacle.GetComponent<RunnerObstacle>());
            settings.FindProperty("response").enumValueIndex = (int)response;
            settings.FindProperty("stumbleSpeed").floatValue = stumbleSpeed;
            settings.ApplyModifiedPropertiesWithoutUndo();
            SerializedObject triggerSettings = new SerializedObject(trigger);
            triggerSettings.FindProperty("obstacle").objectReferenceValue = obstacle.GetComponent<RunnerObstacle>();
            triggerSettings.ApplyModifiedPropertiesWithoutUndo();
        }

        private static void CreateZone(string name, Vector3 position, Vector3 size, RunnerZoneType type)
        {
            GameObject zone = new GameObject(name);
            zone.transform.position = position;
            BoxCollider collider = zone.AddComponent<BoxCollider>();
            collider.isTrigger = true;
            collider.size = size;
            RunnerSpecialZone specialZone = zone.AddComponent<RunnerSpecialZone>();
            SerializedObject settings = new SerializedObject(specialZone);
            settings.FindProperty("zoneType").enumValueIndex = (int)type;
            settings.ApplyModifiedPropertiesWithoutUndo();
        }

        private static Material CreateMaterial(Color color)
        {
            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            Material material = new Material(shader);
            material.color = color;
            return material;
        }

        private static void AddSceneToBuildSettings(string scenePath)
        {
            EditorBuildSettingsScene[] scenes = EditorBuildSettings.scenes;
            if (scenes.Any(item => item.path == scenePath)) return;
            EditorBuildSettings.scenes = scenes.Concat(new[] { new EditorBuildSettingsScene(scenePath, true) }).ToArray();
        }

        private static void EnsureFolder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            string parent = System.IO.Path.GetDirectoryName(path).Replace("\\", "/");
            string folder = System.IO.Path.GetFileName(path);
            if (!AssetDatabase.IsValidFolder(parent)) EnsureFolder(parent);
            AssetDatabase.CreateFolder(parent, folder);
        }
    }
}
