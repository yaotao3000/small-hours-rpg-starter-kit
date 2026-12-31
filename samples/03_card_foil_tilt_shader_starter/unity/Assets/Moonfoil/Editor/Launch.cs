using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Moonfoil
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Card Foil")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("cf12449dc54c54acfb69dd5a4bd5a43f");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
