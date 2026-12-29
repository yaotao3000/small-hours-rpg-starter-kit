// Small Hours Universal Game Asset SDK v2.2.0 (MIT) — https://small-hours-assets.vercel.app/
#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Import the selected Assets folder recursively. Only square 64, 128 and 256 px
    /// PNGs are eligible so an accidental selection cannot reconfigure a 2K PBR map.
    /// </summary>
    public static class SmallHours_IconBatchImporter
    {
        /// <summary>Configure painted icon textures and update a stable catalog asset in place.</summary>
        [MenuItem("Tools/Small Hours/Batch Import Icons & Build Catalog")]
        public static void Build()
        {
            var folder = AssetDatabase.GetAssetPath(Selection.activeObject);
            if (!AssetDatabase.IsValidFolder(folder) || !folder.StartsWith("Assets/", StringComparison.Ordinal))
            {
                EditorUtility.DisplayDialog("Small Hours", "Select an icon folder inside Assets first.", "OK");
                return;
            }
            var paths = new List<string>();
            foreach (var guid in AssetDatabase.FindAssets("t:Texture2D", new[] { folder }))
            {
                var path = AssetDatabase.GUIDToAssetPath(guid);
                if (!path.EndsWith(".png", StringComparison.OrdinalIgnoreCase) ||
                    Path.GetFileName(path).StartsWith("._", StringComparison.Ordinal)) continue;
                var importer = AssetImporter.GetAtPath(path) as TextureImporter;
                if (importer == null) continue;
                importer.GetSourceTextureWidthAndHeight(out int w, out int h);
                if (w == h && (w == 64 || w == 128 || w == 256)) paths.Add(path);
            }
            if (paths.Count == 0) { Debug.LogWarning("No eligible Small Hours icons."); return; }
            paths.Sort(StringComparer.Ordinal);
            // Read Sprite sub-assets only after the import queue has been flushed.
            AssetDatabase.StartAssetEditing();
            try
            {
                foreach (var path in paths)
                {
                    var imp = (TextureImporter)AssetImporter.GetAtPath(path);
                    imp.textureType = TextureImporterType.Sprite;
                    imp.spriteImportMode = SpriteImportMode.Single;
                    imp.spriteBorder = Vector4.zero;
                    imp.alphaSource = TextureImporterAlphaSource.FromInput;
                    imp.alphaIsTransparency = true;
                    imp.mipmapEnabled = false;
                    imp.maxTextureSize = Math.Max(256, imp.maxTextureSize);
                    imp.textureCompression = TextureImporterCompression.Uncompressed;
                    imp.filterMode = FilterMode.Bilinear; // Painted highlights benefit from interpolation.
                    imp.wrapMode = TextureWrapMode.Clamp;
                    imp.SaveAndReimport();
                }
            }
            finally { AssetDatabase.StopAssetEditing(); }

            var entries = new List<SmallHours_IconCatalog.Entry>();
            foreach (var path in paths)
            {
                var sprite = AssetDatabase.LoadAssetAtPath<Sprite>(path);
                if (!sprite) throw new InvalidDataException("Sprite import failed at " + path);
                string category = "";
                foreach (var part in path.Substring(folder.Length + 1).Split('/'))
                    if (part != Path.GetFileName(path) && !part.Contains("64x64") &&
                        !part.Contains("128x128") && !part.Contains("256x256")) category = part;
                entries.Add(new SmallHours_IconCatalog.Entry {
                    id = Path.GetFileNameWithoutExtension(path), category = category, sprite = sprite
                });
            }
            // Preserve the original GUID, scene bindings and manually assigned fallback.
            string output = folder + "/SmallHours_IconCatalog.asset";
            var catalog = AssetDatabase.LoadAssetAtPath<SmallHours_IconCatalog>(output);
            if (!catalog)
            {
                catalog = ScriptableObject.CreateInstance<SmallHours_IconCatalog>();
                AssetDatabase.CreateAsset(catalog, output);
            }
            Undo.RecordObject(catalog, "Build icon catalog");
            catalog.entries = entries;
            catalog.Rebuild();
            EditorUtility.SetDirty(catalog);
            AssetDatabase.SaveAssets();
            EditorGUIUtility.PingObject(catalog);
        }
    }
}
#endif
