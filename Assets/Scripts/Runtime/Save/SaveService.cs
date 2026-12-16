using System;
using System.IO;
using UnityEngine;

namespace SubwayNexus.Save
{
    public sealed class SaveService
    {
        private const string SaveFileName = "subway_nexus_save.json";
        private readonly string storageDirectory;
        private string SavePath => Path.Combine(storageDirectory, SaveFileName);
        private string BackupPath => SavePath + ".bak";
        public SaveService(string storageDirectory = null)
        {
            this.storageDirectory = string.IsNullOrWhiteSpace(storageDirectory)
                ? Application.persistentDataPath
                : storageDirectory;
        }

        public SaveData Current { get; private set; } = new SaveData();
        public event Action SaveLoaded;
        public event Action SaveWritten;

        public bool Load()
        {
            try
            {
                if (!File.Exists(SavePath))
                {
                    if (TryRestoreBackup())
                    {
                        SaveLoaded?.Invoke();
                        return true;
                    }
                    Current = new SaveData();
                    Current.Normalize();
                    var created = Save();
                    SaveLoaded?.Invoke();
                    return created;
                }

                var loaded = DeserializeSave(File.ReadAllText(SavePath));
                Current = loaded;
                Current.Normalize();
                SaveLoaded?.Invoke();
                return true;
            }
            catch (Exception exception)
            {
                Debug.LogWarning($"Save load failed; checking recovery backup. {exception.Message}");
                if (TryRestoreBackup())
                {
                    SaveLoaded?.Invoke();
                    return true;
                }
                Current = new SaveData();
                Current.Normalize();
                return false;
            }
        }

        private static SaveData DeserializeSave(string json)
        {
            if (string.IsNullOrWhiteSpace(json))
                throw new InvalidDataException("Save file is empty.");
            string trimmed = json.Trim();
            if (trimmed[0] != '{' || trimmed[trimmed.Length - 1] != '}')
                throw new InvalidDataException("Save file is not a complete JSON object.");
            var data = JsonUtility.FromJson<SaveData>(trimmed);
            if (data == null) throw new InvalidDataException("Save file contained no data.");
            return data;
        }

        private bool TryRestoreBackup()
        {
            try
            {
                if (!File.Exists(BackupPath)) return false;
                var recovered = DeserializeSave(File.ReadAllText(BackupPath));
                recovered.Normalize();
                Current = recovered;
                File.Copy(BackupPath, SavePath, true);
                Debug.LogWarning("Save data was recovered from the last known-good backup.");
                return true;
            }
            catch (Exception recoveryException)
            {
                Debug.LogError($"Save backup recovery failed: {recoveryException.Message}");
                return false;
            }
        }

        public bool Save()
        {
            var temporaryPath = SavePath + ".tmp";
            var backupPath = BackupPath;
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
                    if (File.Exists(backupPath)) File.Delete(backupPath);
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
