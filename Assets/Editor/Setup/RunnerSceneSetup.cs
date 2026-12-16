using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using SubwayNexus.Bootstrap;
using SubwayNexus.Gameplay;
using SubwayNexus.Graphics;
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
            EnsureUniversalRenderPipeline();
            EnsureFolder("Assets/Art");
            EnsureFolder("Assets/Art/Materials");
            EnsureFolder("Assets/Art/Profiles");
            RunnerTuning tuning = AssetDatabase.LoadAssetAtPath<RunnerTuning>(TuningPath);
            if (tuning == null)
            {
                tuning = ScriptableObject.CreateInstance<RunnerTuning>();
                AssetDatabase.CreateAsset(tuning, TuningPath);
            }

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
            GameObject bootstrap = new GameObject("Game Bootstrap");
            bootstrap.AddComponent<GameBootstrap>();
            GameObject graphicsManager = new GameObject("Graphics Quality Manager");
            graphicsManager.AddComponent<GraphicsQualityController>();

            GameObject environment = new GameObject("Environment Lighting");
            EnvironmentLightingController lighting = environment.AddComponent<EnvironmentLightingController>();
            Light sun = GameObject.Find("Directional Light")?.GetComponent<Light>();
            SerializedObject lightingSettings = new SerializedObject(lighting);
            lightingSettings.FindProperty("sun").objectReferenceValue = sun;
            lightingSettings.FindProperty("animateDayCycle").boolValue = true;
            lightingSettings.FindProperty("fullCycleSeconds").floatValue = 900f;
            lightingSettings.FindProperty("timeOfDay").floatValue = 0.32f;
            Gradient dayGradient = new Gradient();
            dayGradient.SetKeys(
                new[] {
                    new GradientColorKey(new Color(0.12f, 0.18f, 0.34f), 0f),
                    new GradientColorKey(new Color(1f, 0.48f, 0.24f), 0.25f),
                    new GradientColorKey(new Color(1f, 0.94f, 0.82f), 0.5f),
                    new GradientColorKey(new Color(1f, 0.42f, 0.2f), 0.75f),
                    new GradientColorKey(new Color(0.12f, 0.18f, 0.34f), 1f)
                },
                new[] { new GradientAlphaKey(1f, 0f), new GradientAlphaKey(1f, 1f) });
            lightingSettings.FindProperty("sunColor").gradientValue = dayGradient;
            lightingSettings.ApplyModifiedPropertiesWithoutUndo();
            CreatePostProcessingVolume();

            GameObject track = GameObject.CreatePrimitive(PrimitiveType.Cube);
            track.name = "Subway Track";
            track.transform.position = new Vector3(0f, -0.25f, 45f);
            track.transform.localScale = new Vector3(8f, 0.5f, 100f);
            track.GetComponent<Renderer>().sharedMaterial = CreateMaterialAsset("Assets/Art/Materials/Track_PBR.mat", new Color(0.055f, 0.065f, 0.085f), 0.68f, 0.82f, Color.black);
            SurfaceMaterialController trackSurface = track.AddComponent<SurfaceMaterialController>();
            SerializedObject trackSurfaceSettings = new SerializedObject(trackSurface);
            trackSurfaceSettings.FindProperty("tint").colorValue = new Color(0.055f, 0.065f, 0.085f);
            trackSurfaceSettings.FindProperty("metallic").floatValue = 0.68f;
            trackSurfaceSettings.FindProperty("smoothness").floatValue = 0.82f;
            trackSurfaceSettings.FindProperty("wetness").floatValue = 0.24f;
            trackSurfaceSettings.ApplyModifiedPropertiesWithoutUndo();
            CreateVisualRail("Left Rail", -3.15f);
            CreateVisualRail("Center Rail", 0f);
            CreateVisualRail("Right Rail", 3.15f);
            CreateStationVisualSet();

            GameObject player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            player.name = "Runner Player";
            player.transform.position = Vector3.up;
            Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
            CharacterController characterController = player.AddComponent<CharacterController>();
            characterController.height = 2f;
            characterController.radius = 0.42f;
            characterController.center = Vector3.zero;
            player.AddComponent<GameInput>();
            player.AddComponent<RunnerPauseController>();
            RunnerMovementController movement = player.AddComponent<RunnerMovementController>();
            SerializedObject movementSettings = new SerializedObject(movement);
            movementSettings.FindProperty("tuning").objectReferenceValue = tuning;
            movementSettings.FindProperty("inputSource").objectReferenceValue = player.GetComponent<GameInput>();
            movementSettings.ApplyModifiedPropertiesWithoutUndo();

            RunnerVisualEffects effects = player.AddComponent<RunnerVisualEffects>();
            ParticleSystem runDust = CreateParticleEffect(player.transform, "Run Dust", true, 0.18f, 8);
            ParticleSystem jumpBurst = CreateParticleEffect(player.transform, "Jump Burst", false, 0.3f, 18);
            ParticleSystem slideSparks = CreateParticleEffect(player.transform, "Slide Sparks", true, 0.15f, 12);
            ParticleSystem railSparks = CreateParticleEffect(player.transform, "Rail Sparks", true, 0.12f, 16);
            ParticleSystem impactBurst = CreateParticleEffect(player.transform, "Impact Burst", false, 0.25f, 24);
            SerializedObject effectSettings = new SerializedObject(effects);
            effectSettings.FindProperty("runDust").objectReferenceValue = runDust;
            effectSettings.FindProperty("jumpBurst").objectReferenceValue = jumpBurst;
            effectSettings.FindProperty("slideSparks").objectReferenceValue = slideSparks;
            effectSettings.FindProperty("railSparks").objectReferenceValue = railSparks;
            effectSettings.FindProperty("impactBurst").objectReferenceValue = impactBurst;
            effectSettings.ApplyModifiedPropertiesWithoutUndo();
            player.AddComponent<GraphicsGameplayBridge>();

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
            cameraObject.AddComponent<CameraMotionEffects>();
            UniversalAdditionalCameraData cameraData = cameraObject.GetComponent<UniversalAdditionalCameraData>();
            if (cameraData == null) cameraData = cameraObject.AddComponent<UniversalAdditionalCameraData>();
            cameraData.renderPostProcessing = true;

            CreateObstacle("Obstacle Left", new Vector3(-2.6f, 0.8f, 18f), ObstacleResponse.Stumble, 3f);
            CreateObstacle("Obstacle Center", new Vector3(0f, 0.8f, 30f), ObstacleResponse.StopRun, 0f);
            CreateObstacle("Obstacle Right", new Vector3(2.6f, 0.8f, 42f), ObstacleResponse.Stumble, 2f);
            CreateZone("Rail Grind Zone", new Vector3(0f, 0.3f, 52f), new Vector3(2f, 1f, 8f), RunnerZoneType.RailGrind);
            CreateZone("Ramp Launch Zone", new Vector3(0f, 0.3f, 68f), new Vector3(3f, 1f, 3f), RunnerZoneType.RampLaunch);

            EditorSceneManager.SaveScene(scene, ScenePath);
            AddSceneToBuildSettings(ScenePath);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            EditorUtility.DisplayDialog("Subway Nexus", "Playable Runner scene created with movement, lighting, camera and particle feedback systems.", "OK");
        }

        private static void EnsureUniversalRenderPipeline()
        {
            const string pipelinePath = "Assets/Settings/SubwayNexus_URP.asset";
            UniversalRenderPipelineAsset pipeline = AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(pipelinePath);
            if (pipeline == null)
            {
                pipeline = UniversalRenderPipelineAsset.Create();
                pipeline.name = "SubwayNexus_URP";
                AssetDatabase.CreateAsset(pipeline, pipelinePath);
                SerializedObject pipelineSettings = new SerializedObject(pipeline);
                SerializedProperty renderers = pipelineSettings.FindProperty("m_RendererDataList");
                if (renderers != null)
                {
                    for (int i = 0; i < renderers.arraySize; i++)
                    {
                        UnityEngine.Object rendererData = renderers.GetArrayElementAtIndex(i).objectReferenceValue;
                        if (rendererData != null && !AssetDatabase.Contains(rendererData))
                            AssetDatabase.AddObjectToAsset(rendererData, pipeline);
                    }
                }
                pipelineSettings.ApplyModifiedPropertiesWithoutUndo();
            }

            GraphicsSettings.defaultRenderPipeline = pipeline;
            int activeQuality = QualitySettings.GetQualityLevel();
            for (int i = 0; i < QualitySettings.names.Length; i++)
            {
                QualitySettings.SetQualityLevel(i, false);
                QualitySettings.renderPipeline = null;
            }
            if (QualitySettings.names.Length > 0)
                QualitySettings.SetQualityLevel(Mathf.Clamp(activeQuality, 0, QualitySettings.names.Length - 1), false);
            EditorUtility.SetDirty(pipeline);
            AssetDatabase.SaveAssets();
        }
        private static void CreatePostProcessingVolume()
        {
            const string profilePath = "Assets/Art/Profiles/Runner_PostProcessing.asset";
            VolumeProfile profile = AssetDatabase.LoadAssetAtPath<VolumeProfile>(profilePath);
            if (profile == null) profile = ScriptableObject.CreateInstance<VolumeProfile>();

            if (!profile.TryGet(out Bloom bloom)) bloom = profile.Add<Bloom>(true);
            bloom.active = true;
            bloom.intensity.overrideState = true;
            bloom.intensity.value = 0.22f;
            bloom.threshold.overrideState = true;
            bloom.threshold.value = 1.15f;

            if (!profile.TryGet(out Vignette vignette)) vignette = profile.Add<Vignette>(true);
            vignette.active = true;
            vignette.intensity.overrideState = true;
            vignette.intensity.value = 0.12f;
            vignette.smoothness.overrideState = true;
            vignette.smoothness.value = 0.5f;

            if (!profile.TryGet(out ColorAdjustments color)) color = profile.Add<ColorAdjustments>(true);
            color.active = true;
            color.contrast.overrideState = true;
            color.contrast.value = 8f;
            color.saturation.overrideState = true;
            color.saturation.value = 6f;

            if (AssetDatabase.LoadAssetAtPath<VolumeProfile>(profilePath) == null)
                AssetDatabase.CreateAsset(profile, profilePath);
            EditorUtility.SetDirty(profile);

            GameObject volumeObject = new GameObject("Global Post Processing");
            Volume volume = volumeObject.AddComponent<Volume>();
            volume.isGlobal = true;
            volume.priority = 1f;
            volume.sharedProfile = profile;
        }

        private static ParticleSystem CreateParticleEffect(Transform parent, string name, bool looping, float lifetime, int rate)
        {
            GameObject child = new GameObject(name);
            child.transform.SetParent(parent, false);
            child.transform.localPosition = new Vector3(0f, 0.12f, -0.45f);
            ParticleSystem particles = child.AddComponent<ParticleSystem>();
            var main = particles.main;
            main.playOnAwake = false;
            main.loop = looping;
            main.duration = 1f;
            main.startLifetime = lifetime;
            main.startSpeed = 1.2f;
            main.startSize = 0.12f;
            main.maxParticles = 48;
            var emission = particles.emission;
            emission.enabled = true;
            emission.rateOverTime = looping ? rate : 0;
            if (!looping)
            {
                emission.SetBursts(new[] { new ParticleSystem.Burst(0f, (short)Mathf.Clamp(rate, 1, 48)) });
            }
            var shape = particles.shape;
            shape.enabled = true;
            shape.shapeType = ParticleSystemShapeType.Cone;
            shape.angle = 22f;
            shape.radius = 0.12f;
            particles.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            return particles;
        }

        private static void CreateObstacle(string name, Vector3 position, ObstacleResponse response, float stumbleSpeed)
        {
            GameObject obstacle = GameObject.CreatePrimitive(PrimitiveType.Cube);
            obstacle.name = name;
            obstacle.transform.position = position;
            obstacle.transform.localScale = new Vector3(1.5f, 1.6f, 0.8f);
            obstacle.GetComponent<Renderer>().sharedMaterial = CreateMaterialAsset("Assets/Art/Materials/Obstacle_PBR.mat", new Color(0.72f, 0.16f, 0.055f), 0.38f, 0.62f, Color.black);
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

        private static void CreateStationVisualSet()
        {
            Material concrete = CreateMaterialAsset("Assets/Art/Materials/Station_Concrete.mat",
                new Color(0.16f, 0.19f, 0.25f), 0.12f, 0.48f, Color.black);
            Material trainPaint = CreateMaterialAsset("Assets/Art/Materials/Train_PBR.mat",
                new Color(0.035f, 0.19f, 0.28f), 0.78f, 0.88f, Color.black);
            Material glass = CreateMaterialAsset("Assets/Art/Materials/Train_Glass.mat",
                new Color(0.012f, 0.035f, 0.055f), 0.35f, 0.96f, Color.black);
            Material goldLight = CreateNeonPulseMaterial("Assets/Art/Materials/Station_Gold_Emission.mat", new Color(1f, 0.58f, 0.12f), new Color(1f, 0.38f, 0.06f), 1.2f);

            GameObject train = GameObject.CreatePrimitive(PrimitiveType.Cube);
            train.name = "Metro Train - Visual Showcase";
            train.transform.position = new Vector3(4.7f, 1.7f, 45f);
            train.transform.localScale = new Vector3(2.35f, 3.4f, 52f);
            train.GetComponent<Renderer>().sharedMaterial = trainPaint;
            Object.DestroyImmediate(train.GetComponent<Collider>());

            for (int i = 0; i < 10; i++)
            {
                GameObject window = GameObject.CreatePrimitive(PrimitiveType.Cube);
                window.name = "Train Window " + (i + 1);
                window.transform.position = new Vector3(3.505f, 2.05f, 21f + i * 5.2f);
                window.transform.localScale = new Vector3(0.035f, 1.05f, 3.7f);
                window.GetComponent<Renderer>().sharedMaterial = glass;
                Object.DestroyImmediate(window.GetComponent<Collider>());
            }

            for (int i = 0; i < 7; i++)
            {
                float z = 5f + i * 14f;
                CreateSceneryCube("Station Left Column " + i, new Vector3(-6.1f, 2.8f, z),
                    new Vector3(0.7f, 5.6f, 0.8f), concrete);
                CreateSceneryCube("Station Right Column " + i, new Vector3(6.1f, 2.8f, z),
                    new Vector3(0.7f, 5.6f, 0.8f), concrete);
                CreateSceneryCube("Overhead Gold Light " + i, new Vector3(0f, 5.4f, z),
                    new Vector3(7.5f, 0.08f, 0.18f), goldLight);
            }

            CreateSceneryCube("Station Back Wall", new Vector3(0f, 3.1f, 96f),
                new Vector3(14f, 6.2f, 0.6f), concrete);
        }

        private static void CreateSceneryCube(string name, Vector3 position, Vector3 scale, Material material)
        {
            GameObject item = GameObject.CreatePrimitive(PrimitiveType.Cube);
            item.name = name;
            item.transform.position = position;
            item.transform.localScale = scale;
            item.GetComponent<Renderer>().sharedMaterial = material;
            Object.DestroyImmediate(item.GetComponent<Collider>());
        }

        private static void CreateVisualRail(string name, float x)
        {
            GameObject rail = GameObject.CreatePrimitive(PrimitiveType.Cube);
            rail.name = name;
            rail.transform.position = new Vector3(x, 0.025f, 45f);
            rail.transform.localScale = new Vector3(0.16f, 0.05f, 100f);
            Object.DestroyImmediate(rail.GetComponent<Collider>());
            rail.GetComponent<Renderer>().sharedMaterial = CreateMaterialAsset(
                "Assets/Art/Materials/Rail_PBR.mat", new Color(0.24f, 0.29f, 0.36f), 0.92f, 0.88f, Color.black);

            GameObject neon = GameObject.CreatePrimitive(PrimitiveType.Cube);
            neon.name = name + " Cyan Edge";
            neon.transform.position = new Vector3(x * 0.985f, 0.055f, 45f);
            neon.transform.localScale = new Vector3(0.035f, 0.025f, 100f);
            Object.DestroyImmediate(neon.GetComponent<Collider>());
            neon.GetComponent<Renderer>().sharedMaterial = CreateNeonPulseMaterial(
                "Assets/Art/Materials/Neon_Cyan.mat", new Color(0.02f, 0.7f, 0.9f), new Color(0.02f, 0.7f, 0.9f), 2.1f);
            SurfaceMaterialController surface = neon.AddComponent<SurfaceMaterialController>();
            SerializedObject surfaceSettings = new SerializedObject(surface);
            surfaceSettings.FindProperty("tint").colorValue = new Color(0.02f, 0.7f, 0.9f);
            surfaceSettings.FindProperty("emissionStrength").floatValue = 0.65f;
            surfaceSettings.ApplyModifiedPropertiesWithoutUndo();
        }

        private static Material CreateNeonPulseMaterial(string path, Color baseColor, Color emission, float pulseSpeed)
        {
            Material material = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (material == null)
            {
                Shader shader = Shader.Find("Subway Nexus/Neon Pulse");
                if (shader == null)
                {
                    Debug.LogError("Subway Nexus/Neon Pulse shader was not found. Reimport Assets/Shaders/URP/NeonPulse.shader.");
                    return null;
                }
                material = new Material(shader);
                AssetDatabase.CreateAsset(material, path);
            }
            material.SetColor("_BaseColor", baseColor);
            material.SetColor("_EmissionColor", emission);
            material.SetColor("_RimColor", emission * 0.65f);
            material.SetFloat("_PulseSpeed", pulseSpeed);
            material.SetFloat("_PulseMin", 0.35f);
            material.SetFloat("_PulseMax", 1.4f);
            material.SetFloat("_FresnelPower", 3f);
            EditorUtility.SetDirty(material);
            return material;
        }
        private static Material CreateMaterialAsset(string path, Color color, float metallic, float smoothness, Color emission)
        {
            Material material = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (material == null)
            {
                Shader shader = Shader.Find("Universal Render Pipeline/Lit");
                if (shader == null) shader = Shader.Find("Standard");
                if (shader == null) return null;
                material = new Material(shader);
                AssetDatabase.CreateAsset(material, path);
            }
            if (material.HasProperty("_BaseColor")) material.SetColor("_BaseColor", color);
            else material.color = color;
            if (material.HasProperty("_Metallic")) material.SetFloat("_Metallic", Mathf.Clamp01(metallic));
            if (material.HasProperty("_Smoothness")) material.SetFloat("_Smoothness", Mathf.Clamp01(smoothness));
            if (material.HasProperty("_EmissionColor"))
            {
                material.SetColor("_EmissionColor", emission);
                if (emission.maxColorComponent > 0f) material.EnableKeyword("_EMISSION");
            }
            EditorUtility.SetDirty(material);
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