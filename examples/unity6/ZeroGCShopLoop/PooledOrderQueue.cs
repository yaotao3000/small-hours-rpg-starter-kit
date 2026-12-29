// Small Hours Universal Game Asset SDK v2.3.0 (MIT) — https://small-hours-assets.vercel.app/
using System;

namespace SmallHours.StarterKit
{
    /// <summary>A bounded FIFO. Only construction allocates storage for orders.</summary>
    public sealed class PooledOrderQueue
    {
        /// <summary>Store numeric IDs and prices inline, keeping UI strings outside the queue.</summary>
        public readonly struct Ticket
        {
            public readonly int Slot;
            public readonly int Price;

            public Ticket(int slot, int price)
            {
                Slot = slot;
                Price = price;
            }
        }

        private readonly Ticket[] tickets;
        private int head;
        private int tail;
        // Count distinguishes a full ring from an empty one when head equals tail.
        public int Count { get; private set; }

        /// <summary>Allocate the entire queue before entering the simulation loop.</summary>
        /// <param name="capacity">Maximum simultaneous orders, at least one.</param>
        public PooledOrderQueue(int capacity)
        {
            if (capacity <= 0) throw new ArgumentOutOfRangeException(nameof(capacity));
            tickets = new Ticket[capacity];
        }

        /// <summary>Refuse an overflow without overwriting the oldest customer.</summary>
        /// <param name="ticket">The order to copy into the next free slot.</param>
        public bool TryEnqueue(Ticket ticket)
        {
            if (Count == tickets.Length) return false;
            tickets[tail] = ticket;
            tail = (tail + 1) % tickets.Length;
            Count++;
            return true;
        }

        /// <summary>Read the oldest ticket without committing a sale.</summary>
        /// <param name="ticket">The next order, or the default value on failure.</param>
        public bool TryPeek(out Ticket ticket)
        {
            ticket = Count == 0 ? default : tickets[head];
            return Count != 0;
        }

        /// <summary>Remove one ticket after service, returning false on an empty queue.</summary>
        /// <param name="ticket">The served order, or the default value on failure.</param>
        public bool TryDequeue(out Ticket ticket)
        {
            if (!TryPeek(out ticket)) return false;
            head = (head + 1) % tickets.Length;
            Count--;
            return true;
        }
    }
}
