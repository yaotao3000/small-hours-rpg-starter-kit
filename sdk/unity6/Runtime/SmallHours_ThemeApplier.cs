// Small Hours Universal Game Asset SDK v2.1.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using UnityEngine;
using UnityEngine.UI;

namespace SmallHours.StarterKit
{
    /// <summary>Bind logical parts to uGUI Images. No hierarchy search or per-frame update is needed.</summary>
    public sealed class SmallHours_ThemeApplier : MonoBehaviour
    {
        /// <summary>Use button_gold_normal for a stateful button, or any other PNG stem for a fixed Image.</summary>
        [Serializable]
        public sealed class Binding
        {
            public Image target;
            public string key;
        }

        public SmallHours_ThemeDatabase database;
        public Binding[] bindings = Array.Empty<Binding>();
        public string initialTheme = "LanternWalnut";

        /// <summary>Install the chosen default when this canvas first becomes active.</summary>
        private void Start() => ApplyTheme(initialTheme);

        /// <summary>Switch matching Images and related sprite-swap states. Missing parts keep their current art.</summary>
        /// <param name="theme">LanternWalnut, MoonlitArcane, EmeraldGrove or a custom skin.</param>
        public void ApplyTheme(string theme)
        {
            if (!database) return;
            var art = database.Resolve(theme);
            foreach (var binding in bindings)
            {
                if (binding == null || !binding.target || string.IsNullOrEmpty(binding.key) ||
                    !art.TryGetValue(binding.key, out Sprite sprite)) continue;
                var image = binding.target;
                image.sprite = sprite;
                // Fixed portraits have no border. Slicing them would distort the original aspect.
                image.type = sprite.border == Vector4.zero ? Image.Type.Simple : Image.Type.Sliced;
                image.fillCenter = true;
                if (!binding.key.EndsWith("_normal", StringComparison.Ordinal) ||
                    !image.TryGetComponent<Button>(out var button)) continue;
                string prefix = binding.key.Substring(0, binding.key.Length - "normal".Length);
                if (!art.TryGetValue(prefix + "hover", out var hover) ||
                    !art.TryGetValue(prefix + "pressed", out var down) ||
                    !art.TryGetValue(prefix + "disabled", out var disabled)) continue;
                button.targetGraphic = image;
                button.transition = Selectable.Transition.SpriteSwap;
                button.spriteState = new SpriteState {
                    highlightedSprite = hover, selectedSprite = hover,
                    pressedSprite = down, disabledSprite = disabled
                };
            }
        }
    }
}
