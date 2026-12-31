using UnityEditor;
using UnityEditor.SceneManagement;

namespace SmallHours.Cauldron
{
    static class Launch
    {
        [MenuItem("Tools/Small Hours/Play Cozy Alchemy Cauldron")]
        static void Play()
        {
            if (EditorApplication.isPlayingOrWillChangePlaymode) return;
            string path = AssetDatabase.GUIDToAssetPath("a0da74551179440a5acffc02ae20d5dc");
            if (string.IsNullOrEmpty(path) || !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            EditorSceneManager.OpenScene(path);
            EditorApplication.EnterPlaymode();
        }
    }
}
