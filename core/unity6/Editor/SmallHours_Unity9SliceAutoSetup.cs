#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;

// Place this file in an Editor folder. Copy the JSON and ui_themes together
// anywhere under Assets. Both the loose PNG layout and the Unity package work.
// Only PNGs explicitly named by the manifest are changed.
public static class SmallHours_Unity9SliceAutoSetup
{
    [Serializable] private class Pack
    {
        public int version = 0;
        public SpriteSpec[] sprites = null;
        public SpriteSpec[] icons = null;
    }
    [Serializable] private class SpriteSpec
    {
        public string path = "";
        public int width = 0, height = 0, left = 0, top = 0, right = 0, bottom = 0;
        public bool sliced = false;
    }

    // Discover the actual case on disk, including on case-insensitive volumes.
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
                settings.spriteMeshType = SpriteMeshType.FullRect;
                imp.SetTextureSettings(settings);
                // Source fields are L/T/R/B. Unity measures from L/B/R/T.
                imp.spriteBorder = new Vector4(s.left, s.bottom, s.right, s.top);
                imp.filterMode = FilterMode.Bilinear;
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
        Debug.Log("Small Hours configured " + seen.Count + " UI sprites.");
    }
}
#endif
