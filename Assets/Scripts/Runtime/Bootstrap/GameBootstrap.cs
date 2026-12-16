using UnityEngine;
using UnityEngine.SceneManagement;
using SubwayNexus.Core;
using SubwayNexus.Save;
using SubwayNexus.Settings;

namespace SubwayNexus.Bootstrap
{
    [DefaultExecutionOrder(-1000)]
    public sealed class GameBootstrap : MonoBehaviour
    {
        [SerializeField] private bool persistAcrossScenes = true;
        [SerializeField] private string initialGameplayScene = "Runner";
        public static GameBootstrap Instance { get; private set; }
        public GameStateMachine StateMachine { get; private set; }
        public SaveService SaveService { get; private set; }
        public SettingsService SettingsService { get; private set; }

        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            if (persistAcrossScenes) DontDestroyOnLoad(gameObject);
            StateMachine = new GameStateMachine();
            SaveService = new SaveService();
            SettingsService = new SettingsService(SaveService);
            SaveService.Load();
            SettingsService.Apply(SaveService.Current.Settings);
            StateMachine.TransitionTo(GameState.Boot);
            SceneManager.sceneLoaded += HandleSceneLoaded;
        }

        private void Start()
        {
            string activeScene = SceneManager.GetActiveScene().name;
            if (activeScene == "Boot" && Application.CanStreamedLevelBeLoaded(initialGameplayScene))
            {
                StateMachine.TransitionTo(GameState.Loading);
                SceneManager.LoadScene(initialGameplayScene);
            }
            else if (activeScene == initialGameplayScene)
            {
                StateMachine.TransitionTo(GameState.Loading);
                StateMachine.TransitionTo(GameState.Running);
            }
        }

        private void HandleSceneLoaded(Scene scene, LoadSceneMode mode)
        {
            if (scene.name == initialGameplayScene && StateMachine != null &&
                StateMachine.Current == GameState.Loading)
                StateMachine.TransitionTo(GameState.Running);
        }

        private void OnApplicationPause(bool paused) { if (paused) SaveService?.Save(); }
        private void OnApplicationQuit() { SaveService?.Save(); }
        private void OnDestroy()
        {
            SceneManager.sceneLoaded -= HandleSceneLoaded;
            if (Instance == this) Instance = null;
        }
    }
}