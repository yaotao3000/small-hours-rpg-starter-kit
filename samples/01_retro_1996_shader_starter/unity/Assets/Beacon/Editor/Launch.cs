using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Beacon
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Retro 1996")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("65ca1cd2749c64d0bba44616efa6edb9");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
