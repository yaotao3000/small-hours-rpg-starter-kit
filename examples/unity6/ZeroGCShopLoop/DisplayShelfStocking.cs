// Small Hours Universal Game Asset SDK v2.3.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using UnityEngine;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// A rigid display with one hit surface. Cache the anchors in shelf space once.
    /// A missing anchor leaves a hole in the array so product IDs stay stable.
    /// </summary>
    public sealed class DisplayShelfStocking
    {
        private readonly Transform shelf;
        private readonly Vector3?[] slots;

        /// <summary>Keep the caller's fixed layout. Update its entries when a slot moves.</summary>
        /// <param name="shelf">The transform shared by the shelf and its hit surface.</param>
        /// <param name="slots">Local anchor positions, with null marking a missing anchor.</param>
        public DisplayShelfStocking(Transform shelf, Vector3?[] slots)
        {
            if (!shelf) throw new ArgumentNullException(nameof(shelf));
            this.shelf = shelf;
            this.slots = slots ?? throw new ArgumentNullException(nameof(slots));
        }

        /// <summary>Pick the first closest anchor, or return -1 if the shelf is empty.</summary>
        /// <param name="hit">A world-space point such as RaycastHit.point.</param>
        public int Nearest(Vector3 hit)
        {
            Vector3 point = shelf.InverseTransformPoint(hit);
            float distance = float.PositiveInfinity;
            int best = -1;
            for (int i = 0; i < slots.Length; i++)
            {
                // Nullable Vector3 is stored inline. No boxing, sorting or temporary list.
                Vector3? anchor = slots[i];
                if (!anchor.HasValue) continue;
                Vector3 delta = anchor.Value - point;
                // Aim 7.5 cm above the tray at unit scale. Ignore depth on a front-facing shelf.
                float y = delta.y + 0.075f;
                float score = delta.x * delta.x + y * y;
                if (score >= distance) continue;
                best = i;
                distance = score;
            }
            return best;
        }
    }
}
