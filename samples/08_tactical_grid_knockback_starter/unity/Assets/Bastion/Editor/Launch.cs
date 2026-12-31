using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Bastion
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Tactical Grid Knockback")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("13a560ae44a5343b2ac3615112824010");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
