// Small Hours Universal Game Asset SDK v2.1.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using System.IO;
using UnityEngine;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Portable pack.json fields. Keep snake_case names because JsonUtility maps fields literally.
    /// A res:// URI is metadata in Unity. Resolve it to an imported asset before building a player.
    /// </summary>
    [Serializable]
    public sealed class SmallHours_PackManifest
    {
        /// <summary>One scene with an optional positive scale and author-supplied triangle budget.</summary>
        [Serializable]
        public sealed class Model
        {
            public string name, glb;
            public int triangles;
            public float scale = 1f;
        }

        public string id, title, version, kind;
        public string preview_url, store_url;
        public string specs_file, ui_dir, icons_dir, sprites_dir, audio_dir, scene;
        public Model[] models;

        /// <summary>Parse a JSON document and normalize the legacy free UI kind.</summary>
        /// <param name="json">Text from a TextAsset or a trusted file.</param>
        /// <returns>A checked manifest. Invalid documents raise InvalidDataException.</returns>
        public static SmallHours_PackManifest Parse(string json)
        {
            SmallHours_PackManifest pack;
            try { pack = JsonUtility.FromJson<SmallHours_PackManifest>(json); }
            catch (ArgumentException ex) { throw new InvalidDataException("Invalid pack JSON", ex); }
            if (pack == null || string.IsNullOrWhiteSpace(pack.id) ||
                string.IsNullOrWhiteSpace(pack.version) || string.IsNullOrWhiteSpace(pack.title))
                throw new InvalidDataException("Missing pack identity.");
            if (pack.kind == "ui_2d") pack.kind = "ui_theme";
            foreach (var path in new[] { pack.specs_file, pack.ui_dir, pack.icons_dir, pack.sprites_dir, pack.audio_dir, pack.scene })
                if (!string.IsNullOrEmpty(path)) CheckPath(path);
            switch (pack.kind)
            {
                case "ui_theme": CheckPath(pack.specs_file); break;
                case "icon_set": CheckPath(pack.icons_dir); break;
                case "sprites_2d": CheckPath(pack.sprites_dir); break;
                case "audio_pack": CheckPath(pack.audio_dir); break;
                case "model_3d":
                    if (pack.models == null || pack.models.Length == 0)
                        throw new InvalidDataException("Empty model collection.");
                    foreach (var model in pack.models)
                    {
                        if (model == null || string.IsNullOrWhiteSpace(model.name) || model.triangles < 0 ||
                            model.scale < 0 || float.IsInfinity(model.scale) || float.IsNaN(model.scale))
                            throw new InvalidDataException("Invalid model metadata.");
                        CheckPath(model.glb);
                        if (!model.glb.EndsWith(".glb", StringComparison.OrdinalIgnoreCase))
                            throw new InvalidDataException("Expected a GLB path.");
                        // JsonUtility can zero an absent field. Treat zero as unit scale in Unity.
                        if (model.scale == 0) model.scale = 1;
                    }
                    break;
                default: throw new InvalidDataException("Unknown pack kind.");
            }
            return pack;
        }

        /// <summary>Reject absolute filesystem names, traversal and foreign URI schemes.</summary>
        /// <param name="value">A source-relative or Godot project-relative path.</param>
        private static void CheckPath(string value)
        {
            if (string.IsNullOrWhiteSpace(value)) throw new InvalidDataException("Empty pack path.");
            string path = value.StartsWith("res://", StringComparison.Ordinal) ? value.Substring(6) : value;
            if (path.Length == 0 || path.Contains(":") || path.Contains("\\") || path.StartsWith("/") ||
                Array.IndexOf(path.Split('/'), "..") >= 0)
                throw new InvalidDataException("Unsafe pack path.");
        }
    }
}
