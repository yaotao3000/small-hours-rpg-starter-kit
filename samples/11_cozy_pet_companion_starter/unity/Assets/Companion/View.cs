using UnityEngine;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

namespace SmallHours.Companion
{
    // One 16:9 coordinate system for both drawing and hit testing.
    static class View
    {
        public static readonly Color32 Ink = new(28, 23, 48, 255);
        public static readonly Color32 Plum = new(48, 37, 69, 255);
        public static readonly Color32 Cream = new(255, 239, 204, 255);
        public static readonly Color32 Gold = new(255, 194, 92, 255);
        public static readonly Color32 Rose = new(255, 134, 122, 255);
        public static readonly Color32 Mint = new(120, 232, 184, 255);
        public static readonly Color32 Soft = new(204, 192, 218, 255);
        public static readonly Color32 Blue = new(114, 212, 255, 255);
        public static readonly Color32 Line = new(104, 82, 116, 255);

        static float Scale => Mathf.Max(0.001f, Mathf.Min(Screen.width / 1280f, Screen.height / 720f));
        static Vector2 Origin => new Vector2(Screen.width, Screen.height) / 2 - new Vector2(640, 360) * Scale;
        public static Vector2 Pointer
        {
            get
            {
#if ENABLE_INPUT_SYSTEM
                Vector2 p = Mouse.current?.position.ReadValue() ?? Vector2.zero;
#else
                Vector2 p = Input.mousePosition;
#endif
                return (new Vector2(p.x, Screen.height - p.y) - Origin) / Scale;
            }
        }
#if ENABLE_INPUT_SYSTEM
        public static bool Click => Mouse.current?.leftButton.wasPressedThisFrame == true;
        public static bool Held => Mouse.current?.leftButton.isPressed == true;
        public static bool Press(string key) =>
            Keyboard.current?[key] is UnityEngine.InputSystem.Controls.KeyControl k && k.wasPressedThisFrame;
        public static bool SpaceDown => Keyboard.current?.spaceKey.isPressed == true;
#else
        public static bool Click => Input.GetMouseButtonDown(0);
        public static bool Held => Input.GetMouseButton(0);
        public static bool Press(string key) => Input.GetKeyDown(key switch {
            "leftArrow" => "left", "rightArrow" => "right", _ => key
        });
        public static bool SpaceDown => Input.GetKey(KeyCode.Space);
#endif
        static GUIStyle style;
        public static void Begin(Texture2D backdrop)
        {
            GUI.matrix = Matrix4x4.TRS(Origin, Quaternion.identity, new Vector3(Scale, Scale, 1));
            GUI.DrawTexture(new Rect(0, 0, 1280, 720), backdrop);
            style ??= new GUIStyle(GUI.skin.label) {
                alignment = TextAnchor.MiddleCenter, fontStyle = FontStyle.Bold,
                padding = new RectOffset(), wordWrap = false, clipping = TextClipping.Overflow
            };
        }
        public static void Sprite(Texture2D tex, float x, float y, float scale = 4) =>
            GUI.DrawTexture(new Rect(Mathf.Round(x), Mathf.Round(y), tex.width * scale, tex.height * scale), tex);

        public static void Box(float x, float y, float w, float h, Color c)
        {
            if (w <= 0 || h <= 0) return;
            GUI.color = c;
            GUI.DrawTexture(new Rect(x, y, w, h), Texture2D.whiteTexture);
            GUI.color = Color.white;
        }
        public static void Text(float x, float y, string value, int size, Color c)
        {
            style.fontSize = size;
            style.normal.textColor = c;
            GUI.Label(new Rect(x - 320, y - 40, 640, 80), value, style);
        }
        static void Slab(Rect r, Color c)
        {
            Box(r.x + 8, r.y, r.width - 16, r.height, c);
            Box(r.x, r.y + 8, r.width, r.height - 16, c);
            Box(r.x + 4, r.y + 4, r.width - 8, r.height - 8, c);
        }
        public static void Panel(Rect r, Color fill, Color edge)
        {
            Slab(new Rect(r.x, r.y + 5, r.width, r.height), Ink);
            Slab(r, Ink);
            r = Rect.MinMaxRect(r.x + 4, r.y + 4, r.xMax - 4, r.yMax - 4);
            Slab(r, edge);
            Slab(Rect.MinMaxRect(r.x + 4, r.y + 4, r.xMax - 4, r.yMax - 4), fill);
        }
        public static void Button(Rect r, string label, Color c, bool enabled = true)
        {
            Color face = enabled ? c : Line;
            Panel(r, face, enabled && r.Contains(Pointer) ? Color.white : Color.Lerp(face, Cream, .36f));
            Text(r.center.x, r.center.y, label, 27, enabled ? Ink : Soft);
        }
    }
}
