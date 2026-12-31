using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Bistro
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Cozy Cooking Bistro")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("e0fd739a0ef764ed69a4ce1b1bf87523");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
