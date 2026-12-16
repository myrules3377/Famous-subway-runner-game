using UnityEngine;
using SubwayNexus.Core;
using SubwayNexus.Save;
using SubwayNexus.Settings;

namespace SubwayNexus.Bootstrap
{
    [DefaultExecutionOrder(-1000)]
    public sealed class GameBootstrap : MonoBehaviour
    {
        [SerializeField] private bool persistAcrossScenes = true;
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
        }

        private void OnApplicationPause(bool paused) { if (paused) SaveService?.Save(); }
        private void OnApplicationQuit()
        {
            SaveService?.Save();
            if (Instance == this) Instance = null;
        }
        private void OnDestroy() { if (Instance == this) Instance = null; }
    }
}
