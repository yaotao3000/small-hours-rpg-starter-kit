// Small Hours Universal Game Asset SDK v2.1.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using System.Collections.Generic;
using UnityEngine;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Common trigger and state routing for Humanoid heroes, Generic monsters and mechanical props.
    /// Keep imported state names in the Inspector, including the layer prefix for nested graphs.
    /// No avatar replacement or runtime rig conversion is performed.
    /// </summary>
    [DisallowMultipleComponent]
    public class SmallHours_AnimStageController : MonoBehaviour
    {
        [SerializeField] private Animator targetAnimator;
        [SerializeField] private List<string> stateNames = new List<string>();
        [SerializeField] private int layer;
        private int currentIndex = -1;

        // A slash or slam can have the same gameplay meaning without sharing a skeleton.
        private static readonly Dictionary<string, string[]> Aliases =
            new Dictionary<string, string[]>(StringComparer.OrdinalIgnoreCase) {
                ["idle"] = new[] { "Idle", "Rest" }, ["move"] = new[] { "Run", "Walk", "Hop", "Move" },
                ["attack"] = new[] { "Attack", "Slash", "Slam" }, ["hit"] = new[] { "Hit", "Hurt" },
                ["victory"] = new[] { "Victory", "Taunt" }, ["death"] = new[] { "Death", "Die" },
                ["open"] = new[] { "Open", "Pull" }, ["close"] = new[] { "Closed", "Close" },
                ["arm"] = new[] { "Armed" }, ["fire"] = new[] { "Trigger", "Strike" }
            };

        /// <summary>Honor explicit bindings first. A static machine may legitimately lack an Animator.</summary>
        private void Awake()
        {
            if (!targetAnimator) targetAnimator = GetComponentInChildren<Animator>(true);
        }

        /// <summary>Check the actual layer and controller before attempting playback.</summary>
        /// <param name="index">Inspector list offset.</param>
        /// <returns>True for a state present on the active controller.</returns>
        private bool Available(int index) =>
            targetAnimator && targetAnimator.runtimeAnimatorController && targetAnimator.isActiveAndEnabled &&
            layer >= 0 && layer < targetAnimator.layerCount && index >= 0 && index < stateNames.Count &&
            !string.IsNullOrWhiteSpace(stateNames[index]) &&
            targetAnimator.HasState(layer, Animator.StringToHash(stateNames[index]));

        /// <summary>Crossfade in seconds to keep transition length independent of source clip duration.</summary>
        /// <param name="index">Zero-based state index. Invalid indices are safe no-ops.</param>
        public void PlayStateByIndex(int index)
        {
            if (!Available(index)) return;
            currentIndex = index;
            targetAnimator.CrossFadeInFixedTime(stateNames[index], 0.12f, layer, 0f);
        }

        /// <summary>Cycle the list from a UI button, skipping invalid or removed states.</summary>
        public void NextState()
        {
            for (int i = 1; i <= stateNames.Count; i++)
            {
                int next = (currentIndex + i) % stateNames.Count;
                if (Available(next)) { PlayStateByIndex(next); return; }
            }
        }

        /// <summary>Choose the first valid alias from the current controller.</summary>
        /// <param name="action">Gameplay verb, for example attack or fire.</param>
        /// <returns>False if the rig has no matching state.</returns>
        public bool PlaySemantic(string action)
        {
            if (action == null || !Aliases.TryGetValue(action, out var tokens)) return false;
            foreach (var token in tokens)
                for (int i = 0; i < stateNames.Count; i++)
                    if (Available(i) && stateNames[i].IndexOf(token, StringComparison.OrdinalIgnoreCase) >= 0)
                    { PlayStateByIndex(i); return true; }
            return false;
        }

        /// <summary>Signal an authored transition without setting an absent or wrong-type parameter.</summary>
        /// <param name="triggerName">Case-sensitive Animator Trigger parameter.</param>
        public void TriggerParameter(string triggerName)
        {
            if (!targetAnimator || !targetAnimator.runtimeAnimatorController) return;
            foreach (var parameter in targetAnimator.parameters)
                if (parameter.type == AnimatorControllerParameterType.Trigger && parameter.name == triggerName)
                { targetAnimator.SetTrigger(triggerName); return; }
        }
    }
}
