// Small Hours Universal Game Asset SDK v2.3.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using UnityEngine;
using UnityEngine.Profiling;
using Ticket = SmallHours.StarterKit.PooledOrderQueue.Ticket;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Attach to an empty GameObject and press Play. The warmup, control allocation,
    /// formatting and assertions all live outside the measured simulation.
    /// </summary>
    public sealed class ZeroGCAllocationProbe : MonoBehaviour
    {
        private sealed class Shop
        {
            private readonly DisplayShelfStocking shelf;
            private readonly PooledOrderQueue orders = new PooledOrderQueue(3);
            private readonly Vector3[] hits = new Vector3[3];
            private int ticks;
            public int Sales, Rejected, Gold;

            internal Shop(Transform counter)
            {
                var slots = new Vector3?[3];
                for (int i = 0; i < slots.Length; i++)
                {
                    Vector3 tray = new Vector3((i - 1) * 0.4f, 0f, 0f);
                    slots[i] = tray;
                    hits[i] = counter.TransformPoint(tray + new Vector3(0f, 0.075f, 0.2f));
                    orders.TryEnqueue(new Ticket(i, 3 + 2 * i));
                }
                shelf = new DisplayShelfStocking(counter, slots);
            }

            internal void Run(int steps)
            {
                for (int i = 0; i < steps; i++)
                {
                    int phase = i % 6;
                    if (phase == 0) ticks = 3;
                    if (ticks > 0) ticks--;
                    if (phase != 1 && phase != 3) continue;

                    // The first attempt is early. Keep its ticket at the front until ready.
                    if (!orders.TryPeek(out Ticket next)) continue;
                    int selected = shelf.Nearest(hits[next.Slot]);
                    if (ticks > 0 || selected != next.Slot)
                    {
                        Rejected++;
                        continue;
                    }
                    if (!orders.TryDequeue(out Ticket sold)) continue;
                    Sales++;
                    Gold += sold.Price;
                    orders.TryEnqueue(sold);
                }
            }
        }

        private void Start() => RunProbe();

        /// <summary>Run 217 complete service cycles synchronously on the calling thread.</summary>
        [ContextMenu("Run shop probe")]
        public void RunProbe()
        {
            new Shop(transform).Run(180);
            var shop = new Shop(transform);

            // A silent or unsupported thread counter must never look like a 0 B result.
            long controlStart = GC.GetAllocatedBytesForCurrentThread();
            GC.KeepAlive(new byte[128]);
            bool responsive = GC.GetAllocatedBytesForCurrentThread() > controlStart;

            // These two process-wide snapshots can fluctuate or miss reclaimed memory.
            long monoBefore = Profiler.GetMonoUsedSizeLong();
            long heapBefore = GC.GetTotalMemory(false);
            long before = GC.GetAllocatedBytesForCurrentThread();
            shop.Run(1302);
            long allocated = GC.GetAllocatedBytesForCurrentThread() - before;
            long heapDelta = GC.GetTotalMemory(false) - heapBefore;
            long monoDelta = Profiler.GetMonoUsedSizeLong() - monoBefore;

            Debug.Assert(shop.Sales == 217 && shop.Rejected == 217 && shop.Gold == 1083);
            string measure = responsive ? $"{allocated} B" : "unavailable (control failed)";
            Debug.Log($"Shop | 1302 steps | {shop.Sales} sales | {shop.Rejected} rejected | " +
                      $"{shop.Gold} gold | thread allocation {measure} | " +
                      $"Mono used delta {monoDelta} B | heap delta {heapDelta} B");
        }
    }
}
