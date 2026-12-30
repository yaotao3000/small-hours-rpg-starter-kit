// SPDX-License-Identifier: MIT
using UnityEngine;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

namespace SmallHours
{
    [DisallowMultipleComponent, RequireComponent(typeof(Renderer))]
    public sealed class PSX1996ToggleDemo : MonoBehaviour
    {
        static readonly int Snap = Shader.PropertyToID("_VertexSnap");
        static readonly int Affine = Shader.PropertyToID("_AffineUV");
        static readonly int Dither = Shader.PropertyToID("_Dither");

        MaterialPropertyBlock original, active;
        Renderer target;
        bool snap, affine, dither;
        // Several renderers can share the same silent demo session.
        static int listeners;
        static bool savedPause;
        static float savedVolume;

        void OnEnable()
        {
            if (listeners++ == 0)
            {
                savedPause = AudioListener.pause;
                savedVolume = AudioListener.volume;
            }
            AudioListener.pause = true;
            AudioListener.volume = 0f;
            target = GetComponent<Renderer>();
            original ??= new MaterialPropertyBlock();
            active ??= new MaterialPropertyBlock();
            target.GetPropertyBlock(original);
            Material material = target.sharedMaterial;
            if (material == null || !material.HasProperty(Snap) ||
                !material.HasProperty(Affine) || !material.HasProperty(Dither))
            {
                enabled = false;
                return;
            }
            snap = material.GetFloat(Snap) > 0.5f;
            affine = material.GetFloat(Affine) > 0.5f;
            dither = material.GetFloat(Dither) > 0.5f;
            Apply();
        }

        void Update()
        {
#if ENABLE_INPUT_SYSTEM
            Keyboard keyboard = Keyboard.current;
            if (keyboard != null)
                Toggle(keyboard.vKey.wasPressedThisFrame, keyboard.aKey.wasPressedThisFrame,
                       keyboard.dKey.wasPressedThisFrame);
#elif ENABLE_LEGACY_INPUT_MANAGER
            Toggle(Input.GetKeyDown(KeyCode.V), Input.GetKeyDown(KeyCode.A), Input.GetKeyDown(KeyCode.D));
#endif
        }

        public void Toggle(bool vertexKey, bool affineKey, bool ditherKey)
        {
            if (!isActiveAndEnabled || !(vertexKey || affineKey || ditherKey)) return;
            snap ^= vertexKey;
            affine ^= affineKey;
            dither ^= ditherKey;
            Apply();
        }

        void Apply()
        {
            target.GetPropertyBlock(active);
            active.SetFloat(Snap, snap ? 1f : 0f);
            active.SetFloat(Affine, affine ? 1f : 0f);
            active.SetFloat(Dither, dither ? 1f : 0f);
            target.SetPropertyBlock(active);
        }

        void OnDisable()
        {
            if (target) target.SetPropertyBlock(original.isEmpty ? null : original);
            if (--listeners == 0)
            {
                AudioListener.pause = savedPause;
                AudioListener.volume = savedVolume;
            }
        }
    }
}
