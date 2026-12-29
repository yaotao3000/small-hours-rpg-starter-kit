// Small Hours Universal Game Asset SDK v2.2.0 (MIT) — https://small-hours-assets.vercel.app/unity-support
#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;

using System.Text.RegularExpressions;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Import validated Small Hours artwork as Full Rect sprites. The original Complete
    /// preflight checks every source before starting a batch, including case on macOS.
    /// </summary>
    public static class SmallHours_Unity9SliceAutoSetup
    {
        /// <summary>Versioned Complete manifest with optional fixed icon rows.</summary>
        [Serializable] private class Pack
        {
            public int version = 0;
            public SpriteSpec[] sprites = null;
            public SpriteSpec[] icons = null;
        }
        /// <summary>Source dimensions include transparent pixels. Border fields are inward distances.</summary>
        [Serializable] private class SpriteSpec
        {
            public string path = "";
            public int width = 0, height = 0, left = 0, top = 0, right = 0, bottom = 0;
            public bool sliced = false;
        }

        /// <summary>Reject ambiguous case variants before resolving manifest paths.</summary>
        /// <param name="parent">Folder containing the JSON.</param>
        /// <param name="name">Expected child folder.</param>
        /// <param name="required">Throw when the folder is absent.</param>
        /// <returns>Actual on-disk path or null for missing optional art.</returns>
        private static string FindFolder(string parent, string name, bool required)
        {
            string found = null;
            foreach (var dir in Directory.GetDirectories(parent))
            {
                if (!String.Equals(Path.GetFileName(dir), name, StringComparison.OrdinalIgnoreCase)) continue;
                if (found != null) throw new InvalidDataException("Ambiguous folder " + name);
                found = dir.Replace('\\', '/');
            }
            if (required && found == null) throw new DirectoryNotFoundException(parent + "/" + name);
            return found;
        }

        /// <summary>Check all dimensions and border sums before modifying the Complete collection.</summary>
        [MenuItem("Tools/Small Hours/Set up Complete UI sprites")]
        public static void Apply()
        {
            const string filename = "UI_9Slice_Specs_Complete.json";
            var files = Directory.GetFiles("Assets", filename, SearchOption.AllDirectories);
            if (files.Length != 1)
            {
                Debug.LogError("Expected one " + filename + " under Assets. Found " + files.Length);
                return;
            }
            string folder = Path.GetDirectoryName(files[0]).Replace('\\', '/');
            var pack = JsonUtility.FromJson<Pack>(File.ReadAllText(files[0]));
            if (pack == null || pack.version != 1 || pack.sprites == null || pack.sprites.Length == 0)
                throw new InvalidDataException("Unrecognized Small Hours manifest.");
            var ui = FindFolder(folder, "ui_themes", true);
            var icons = FindFolder(folder, "icons_64x64", false);
            var items = new List<SpriteSpec>(pack.sprites);
            if (pack.icons != null && icons != null)
                items.AddRange(pack.icons);
            var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (var s in items)
            {
                if ((!s.path.StartsWith("ui_themes/", StringComparison.Ordinal) &&
                     !s.path.StartsWith("icons_64x64/", StringComparison.Ordinal)) ||
                    s.path.Contains("..") || s.path.Contains("\\") || !s.path.EndsWith(".png") ||
                    !seen.Add(s.path) || Math.Min(Math.Min(s.left, s.right), Math.Min(s.top, s.bottom)) < 0 ||
                    s.left + s.right >= s.width || s.top + s.bottom >= s.height ||
                    s.sliced != (s.left + s.right + s.top + s.bottom > 0))
                    throw new InvalidDataException("Invalid sprite record " + s.path);
                var root = s.path.StartsWith("ui_themes/", StringComparison.Ordinal) ? ui : icons;
                if (root == null) throw new DirectoryNotFoundException(s.path);
                s.path = root + s.path.Substring(s.path.IndexOf('/'));
                var imp = AssetImporter.GetAtPath(s.path) as TextureImporter;
                if (imp == null) throw new FileNotFoundException("Missing texture " + s.path);
                imp.GetSourceTextureWidthAndHeight(out int w, out int h);
                if (w != s.width || h != s.height)
                    throw new InvalidDataException("Unexpected PNG dimensions for " + s.path);
            }
            Import(items, folder);
        }

        /// <summary>Build the same database from the free TXT spec and an adjacent ui_kit directory.</summary>
        [MenuItem("Tools/Small Hours/Set up Free UI sprites")]
        public static void ApplyFree()
        {
            var files = Directory.GetFiles("Assets", "UI_9Slice_Specs.txt", SearchOption.AllDirectories);
            if (files.Length != 1) throw new InvalidDataException("Expected one free UI spec under Assets.");
            string folder = Path.GetDirectoryName(files[0]).Replace('\\', '/');
            var ui = FindFolder(folder, "ui_kit", true);
            var rows = new List<SpriteSpec>();
            // Match only the two data tables, ignoring guide text and recipe examples.
            var pattern = new Regex(@"^(\w+\.png)\s+(\d+)\s*x\s*(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s*$");
            foreach (var line in File.ReadLines(files[0]))
            {
                var match = pattern.Match(line);
                if (!match.Success) continue;
                int Number(int index) => int.Parse(match.Groups[index].Value);
                var row = new SpriteSpec {
                    path = ui + "/" + match.Groups[1].Value, width = Number(2), height = Number(3),
                    left = Number(4), top = Number(5), right = Number(6), bottom = Number(7)
                };
                var imp = AssetImporter.GetAtPath(row.path) as TextureImporter;
                if (imp == null) throw new FileNotFoundException(row.path);
                imp.GetSourceTextureWidthAndHeight(out int w, out int h);
                if (row.width != w || row.height != h || row.left + row.right >= w || row.top + row.bottom >= h)
                    throw new InvalidDataException("Unexpected dimensions or border at " + row.path);
                rows.Add(row);
            }
            if (rows.Count != 46) throw new InvalidDataException("Expected the 46 free starter rows.");
            Import(rows, folder);
        }

        /// <summary>Commit one import batch and persist theme references after Unity flushes the import queue.</summary>
        /// <param name="items">Preflighted absolute project asset paths and source cuts.</param>
        /// <param name="folder">Destination alongside the spec, preserving the existing database GUID.</param>
        private static void Import(List<SpriteSpec> items, string folder)
        {
            try
            {
                AssetDatabase.StartAssetEditing();
                foreach (var s in items)
                {
                    var imp = (TextureImporter)AssetImporter.GetAtPath(s.path);
                    imp.textureType = TextureImporterType.Sprite;
                    imp.spriteImportMode = SpriteImportMode.Single;
                    var settings = new TextureImporterSettings();
                    imp.ReadTextureSettings(settings);
                    // Tight meshes can trim transparent corner padding and move the visual seam.
                    settings.spriteMeshType = SpriteMeshType.FullRect;
                    imp.SetTextureSettings(settings);
                    // Source fields are L/T/R/B. Unity measures from L/B/R/T.
                    imp.spriteBorder = new Vector4(s.left, s.bottom, s.right, s.top);
                    imp.filterMode = FilterMode.Bilinear;
                    // Preserve alpha on painted UI. A metallic mask stores smoothness
                    // in alpha and needs a separate linear-data import policy.
                    imp.alphaSource = TextureImporterAlphaSource.FromInput;
                    imp.alphaIsTransparency = true;
                    imp.mipmapEnabled = false;
                    imp.npotScale = TextureImporterNPOTScale.None;
                    imp.maxTextureSize = Math.Max(2048, imp.maxTextureSize);
                    imp.textureCompression = TextureImporterCompression.Uncompressed;
                    imp.wrapMode = TextureWrapMode.Clamp;
                    imp.SaveAndReimport();
                }
            }
            finally { AssetDatabase.StopAssetEditing(); }
            string output = folder + "/SmallHours_ThemeDatabase.asset";
            var database = AssetDatabase.LoadAssetAtPath<SmallHours_ThemeDatabase>(output);
            if (!database)
            {
                database = ScriptableObject.CreateInstance<SmallHours_ThemeDatabase>();
                AssetDatabase.CreateAsset(database, output);
            }
            var entries = new List<SmallHours_ThemeDatabase.Entry>();
            foreach (var row in items)
            {
                string theme = Path.GetFileName(Path.GetDirectoryName(row.path));
                if (theme.Equals("icons_64x64", StringComparison.OrdinalIgnoreCase)) continue;
                if (theme.Equals("ui_kit", StringComparison.OrdinalIgnoreCase)) theme = "lantern_walnut";
                var sprite = AssetDatabase.LoadAssetAtPath<Sprite>(row.path);
                if (!sprite) throw new InvalidDataException("Missing Sprite at " + row.path);
                entries.Add(new SmallHours_ThemeDatabase.Entry {
                    theme = theme, key = Path.GetFileNameWithoutExtension(row.path), sprite = sprite
                });
            }
            Undo.RecordObject(database, "Build theme database");
            database.entries = entries;
            EditorUtility.SetDirty(database);
            AssetDatabase.SaveAssets();
            Debug.Log("Small Hours configured " + items.Count + " sprites and saved " + output);
        }
    }
}
#endif
