using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Trail
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Road Autotiler")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("38c17df9ad2e5452db4ab5cfa13fa6ea");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
