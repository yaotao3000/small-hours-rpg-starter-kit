using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.BeatClock
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Cozy Rhythm Beat-Clock")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("007f22f54bc314f9d806b5abe0a7715a");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
