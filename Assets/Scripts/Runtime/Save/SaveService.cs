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
                    var created = Save();
                    SaveLoaded?.Invoke();
                    return created;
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
            var temporaryPath = SavePath + ".tmp";
            var backupPath = SavePath + ".bak";
            try
            {
                Current ??= new SaveData();
                Current.Normalize();
                var directory = Path.GetDirectoryName(SavePath);
                if (!string.IsNullOrEmpty(directory)) Directory.CreateDirectory(directory);
                File.WriteAllText(temporaryPath, JsonUtility.ToJson(Current, true));

                if (!File.Exists(SavePath))
                {
                    File.Move(temporaryPath, SavePath);
                }
                else
                {
                    try
                    {
                        File.Replace(temporaryPath, SavePath, backupPath);
                    }
                    catch (PlatformNotSupportedException)
                    {
                        ReplaceWithRecoverableMoves(temporaryPath, backupPath);
                    }
                    catch (IOException)
                    {
                        ReplaceWithRecoverableMoves(temporaryPath, backupPath);
                    }
                    if (File.Exists(backupPath)) File.Delete(backupPath);
                }

                SaveWritten?.Invoke();
                return true;
            }
            catch (Exception exception)
            {
                Debug.LogError($"Save write failed: {exception.Message}");
                TryDelete(temporaryPath);
                return false;
            }
        }

        private void ReplaceWithRecoverableMoves(string temporaryPath, string backupPath)
        {
            if (File.Exists(backupPath)) File.Delete(backupPath);
            File.Move(SavePath, backupPath);
            try
            {
                File.Move(temporaryPath, SavePath);
            }
            catch
            {
                if (!File.Exists(SavePath) && File.Exists(backupPath))
                    File.Move(backupPath, SavePath);
                throw;
            }
        }

        private static void TryDelete(string path)
        {
            try { if (File.Exists(path)) File.Delete(path); }
            catch (Exception cleanupException)
            {
                Debug.LogWarning($"Temporary save cleanup failed: {cleanupException.Message}");
            }
        }
    }
}
