using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Parchment
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Cozy Dialogue")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("ad021adfa92464339bd4b25d32d678e6");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
