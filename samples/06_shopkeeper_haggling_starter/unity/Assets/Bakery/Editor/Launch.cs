using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Bakery
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Shopkeeper Haggling")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("e333227ccc5f0441881825d59f7f2bba");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
