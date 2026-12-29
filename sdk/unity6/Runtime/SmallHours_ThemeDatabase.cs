// Small Hours Universal Game Asset SDK v2.3.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using System.Collections.Generic;
using UnityEngine;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Sprite bindings for every imported theme. The logical key is a PNG stem, independent
    /// of folder spelling, so upgrading artwork does not invalidate scene references.
    /// </summary>
    [CreateAssetMenu(menuName = "Small Hours/Theme Database")]
    public sealed class SmallHours_ThemeDatabase : ScriptableObject
    {
        /// <summary>A panel, button state, slider part or fixed illustration in a named skin.</summary>
        [Serializable]
        public sealed class Entry
        {
            public string theme, key;
            public Sprite sprite;
        }

        public List<Entry> entries = new List<Entry>();

        /// <summary>Normalize both MoonlitArcane and moonlit_arcane to the same key.</summary>
        /// <param name="id">Theme name from a UI button or spec folder.</param>
        /// <returns>Lowercase identifier without separators.</returns>
        public static string Normalize(string id) =>
            (id ?? "").Replace("_", "").Replace(" ", "").ToLowerInvariant();

        /// <summary>Build one lookup per switch. No allocations occur during normal rendering.</summary>
        /// <param name="theme">Skin name such as LanternWalnut or EmeraldGrove.</param>
        /// <returns>Only usable sprite references keyed by filename stem.</returns>
        public Dictionary<string, Sprite> Resolve(string theme)
        {
            var result = new Dictionary<string, Sprite>(StringComparer.OrdinalIgnoreCase);
            string wanted = Normalize(theme);
            foreach (var row in entries)
                if (row != null && row.sprite && !string.IsNullOrEmpty(row.key) && Normalize(row.theme) == wanted)
                    result[row.key] = row.sprite;
            return result;
        }
    }
}
