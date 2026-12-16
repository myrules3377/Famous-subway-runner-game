using System;
using System.IO;
using UnityEngine;

namespace SubwayNexus.Save
{
    public sealed class SaveService
    {
        private const string SaveFileName = "subway_nexus_save.json";
        private string SavePath => Path.Combine(Application.persistentDataPath, SaveFileName);
        public SaveData Current { get; private set; } = new SaveData();
        public event Action SaveLoaded;
        public event Action SaveWritten;

        public bool Load()
        {
            try
            {
                if (!File.Exists(SavePath))
                {
                    Current = new SaveData();
                    Current.Normalize();
                    Save();
                    SaveLoaded?.Invoke();
                    return true;
                }
                var loaded = JsonUtility.FromJson<SaveData>(File.ReadAllText(SavePath));
                Current = loaded ?? new SaveData();
                Current.Normalize();
                SaveLoaded?.Invoke();
                return true;
            }
            catch (Exception exception)
            {
                Debug.LogWarning($"Save load failed; safe defaults restored. {exception.Message}");
                Current = new SaveData();
                Current.Normalize();
                return false;
            }
        }

        public bool Save()
        {
            try
            {
                Current ??= new SaveData();
                Current.Normalize();
                var temporaryPath = SavePath + ".tmp";
                File.WriteAllText(temporaryPath, JsonUtility.ToJson(Current, true));
                if (File.Exists(SavePath))
                {
                    var backupPath = SavePath + ".bak";
                    File.Replace(temporaryPath, SavePath, backupPath);
                    if (File.Exists(backupPath)) File.Delete(backupPath);
                }
                else File.Move(temporaryPath, SavePath);
                SaveWritten?.Invoke();
                return true;
            }
            catch (Exception exception)
            {
                Debug.LogError($"Save write failed: {exception.Message}");
                return false;
            }
        }
    }
}
