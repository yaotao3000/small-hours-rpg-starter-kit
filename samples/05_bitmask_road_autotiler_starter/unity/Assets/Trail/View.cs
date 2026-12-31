using UnityEngine;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

namespace SmallHours.Trail
{
    // Fit the 1280 x 720 design inside the Game view and use the same mapping for input.
    static class View
    {
        public static float Scale => Mathf.Min(Screen.width / 1280f, Screen.height / 720f);
        static Vector2 Origin => new Vector2(Screen.width,Screen.height)*0.5f - new Vector2(640,360)*Scale;
        public static Vector2 Pointer
        {
            get
            {
#if ENABLE_INPUT_SYSTEM
                Vector2 p = Mouse.current?.position.ReadValue() ?? Vector2.zero;
#else
                Vector2 p = Input.mousePosition;
#endif
                return (new Vector2(p.x, Screen.height-p.y)-Origin)/Scale;
            }
        }
#if ENABLE_INPUT_SYSTEM
        public static bool Click => Mouse.current?.leftButton.wasPressedThisFrame == true;
        public static bool Held => Mouse.current?.leftButton.isPressed == true;
        public static bool Press(string key) =>
            Keyboard.current?[key] is UnityEngine.InputSystem.Controls.KeyControl k && k.wasPressedThisFrame;
#else
        public static bool Click => Input.GetMouseButtonDown(0);
        public static bool Held => Input.GetMouseButton(0);
        public static bool Press(string key) => Input.GetKeyDown(key);
#endif
        public static void Begin() => GUI.matrix = Matrix4x4.TRS(Origin,Quaternion.identity,new Vector3(Scale,Scale,1));

        static GUIStyle style;
        public static void Badge(float x, float y, float width, string text)
        {
            style ??= new GUIStyle(GUI.skin.label) {
                alignment = TextAnchor.MiddleCenter, fontSize = 19, wordWrap = false, fontStyle = FontStyle.Bold
            };
            Rect rect = new Rect(x,y,width,46);
            GUI.color = new Color32(33,27,57,235);
            GUI.DrawTexture(rect,Texture2D.whiteTexture);
            GUI.color = new Color32(255,240,205,255);
            GUI.Label(rect,text,style);
            GUI.color = Color.white;
        }
    }
}
