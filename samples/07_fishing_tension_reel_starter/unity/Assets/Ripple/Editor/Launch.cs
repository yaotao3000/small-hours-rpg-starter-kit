using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Ripple
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Fishing Tension Reel")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("0d4b981caad614325b6a404eb3f4a18a");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
