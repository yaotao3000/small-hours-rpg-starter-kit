using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Companion
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Cozy Pet Companion")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("d6f3b8298f542446d82375169db62f4b");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
