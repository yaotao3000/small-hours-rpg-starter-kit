using UnityEngine;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

namespace SmallHours.Parchment
{
    static class View
    {
#if ENABLE_INPUT_SYSTEM
        public static bool Click => Mouse.current?.leftButton.wasPressedThisFrame == true;
        public static bool Press(string key) =>
            Keyboard.current?[key] is UnityEngine.InputSystem.Controls.KeyControl k && k.wasPressedThisFrame;
#else
        public static bool Click => Input.GetMouseButtonDown(0);
        public static bool Press(string key) => Input.GetKeyDown(key);
#endif
    }
}
