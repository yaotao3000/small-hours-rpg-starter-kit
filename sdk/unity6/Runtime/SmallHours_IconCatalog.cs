// Small Hours Universal Game Asset SDK v2.2.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using System.Collections.Generic;
using UnityEngine;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Persistent sprite references with a lazily rebuilt O(1) index. Dictionaries are
    /// runtime caches because Unity serializes lists reliably across domain reloads.
    /// </summary>
    [CreateAssetMenu(menuName = "Small Hours/Icon Catalog")]
    public sealed class SmallHours_IconCatalog : ScriptableObject
    {
        /// <summary>One imported resolution. The largest native size wins duplicate IDs.</summary>
        [Serializable]
        public sealed class Entry
        {
            public string id, category;
            public Sprite sprite;
        }

        public Sprite fallback;
        public List<Entry> entries = new List<Entry>();
        private Dictionary<string, Entry> index;

        /// <summary>Discard stale sprite references after Inspector edits.</summary>
        private void OnValidate() => index = null;

        /// <summary>Rebuild the case-insensitive lookup after editing entries programmatically.</summary>
        public void Rebuild()
        {
            index = new Dictionary<string, Entry>(StringComparer.OrdinalIgnoreCase);
            foreach (var entry in entries)
            {
                if (entry == null || entry.sprite == null || string.IsNullOrWhiteSpace(entry.id)) continue;
                if (!index.TryGetValue(entry.id, out var old) || old.sprite.rect.width < entry.sprite.rect.width)
                    index[entry.id] = entry;
            }
        }

        /// <summary>Resolve a logical icon without allocating a Resources path.</summary>
        /// <param name="id">Case-insensitive filename stem such as hp_vial.</param>
        /// <returns>The best sprite or the optional fallback.</returns>
        public Sprite GetIcon(string id)
        {
            if (index == null) Rebuild();
            return id != null && index.TryGetValue(id, out var entry) ? entry.sprite : fallback;
        }

        /// <summary>Iterate the effective resolution of each matching entry.</summary>
        /// <param name="category">Directory name, or empty to enumerate everything.</param>
        /// <returns>A lazy sequence with one record per logical ID.</returns>
        public IEnumerable<Entry> Filter(string category = "")
        {
            if (index == null) Rebuild();
            foreach (var entry in index.Values)
                if (string.IsNullOrEmpty(category) ||
                    string.Equals(entry.category, category, StringComparison.OrdinalIgnoreCase))
                    yield return entry;
        }
    }
}
