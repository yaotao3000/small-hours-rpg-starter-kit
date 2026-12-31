using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Seasons
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Weather Clock")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("380e56d92cf564ba1b56804e49f3167b");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
