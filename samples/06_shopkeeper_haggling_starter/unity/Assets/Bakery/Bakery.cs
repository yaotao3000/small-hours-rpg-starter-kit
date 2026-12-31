using UnityEngine;
using static SmallHours.Bakery.View;

namespace SmallHours.Bakery
{
    public sealed class Bakery : MonoBehaviour
    {
        public Texture2D counter, pip, grin, worry, coin;
        const int Budget = 112;
        static readonly Rect Track = new(772, 336, 364, 56);
        static readonly Rect Offer = new(764, 460, 380, 76);
        int markup, gold;
        bool dragging, refused;
        float pop;
        int Price => 100 + markup;

        void Adjust(int value)
        {
            markup = Mathf.Clamp(value, -10, 25);
            refused = false;
        }

        void Update()
        {
            pop = Mathf.Max(0, pop - Time.deltaTime);
            bool submit = Press("space") || (Click && Offer.Contains(Pointer));
            if (Press("r") || (gold > 0 && submit))
            {
                gold = 0;
                pop = 0;
                dragging = false;
                Adjust(0);
                return;
            }
            if (gold > 0) return;
            if (Click) dragging = new Rect(Track.x - 16, Track.y, Track.width + 32, Track.height).Contains(Pointer);
            if (dragging)
            {
                Adjust(Mathf.RoundToInt((Pointer.x - Track.x) * 35 / Track.width) - 10);
                dragging = Held;
            }
            if (Press("leftArrow")) Adjust(markup - 1);
            if (Press("rightArrow")) Adjust(markup + 1);
            if (!submit) return;

            refused = Price > Budget;
            if (!refused)
            {
                gold = Price;
                pop = 1.6f;
                dragging = false;
            }
        }

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint) return;
            Begin(counter);
            bool sold = gold > 0, high = Price > Budget;
            Color accent = high ? Rose : Mint;
            string speech = sold ? "A deal! Thanks, baker!" : refused ? $"I only have {Budget} G..." :
                high ? "That's a bit steep..." : markup < 0 ? "What a bargain!" :
                markup > 5 ? "I can stretch to that." : "One honey loaf, please!";
            float hop = sold ? Mathf.Max(0, pop - 1) * Mathf.Sin(pop * 21) * 25 : 0;
            Sprite(sold || markup < 0 ? grin : high ? worry : pip, 172, 156 - Mathf.Abs(hop));
            Panel(new Rect(136, 40, 464, 88), Cream, Gold);
            Box(338, 124, 28, 12, Ink);
            Box(342, 120, 20, 12, Cream);
            Box(346, 130, 12, 10, Ink);
            Text(368, 84, speech, 30, Ink);

            Panel(new Rect(716, 72, 476, 576), Plum, Gold);
            Text(954, 132, "Honey loaf", 44, Cream);
            Text(954, 187, "BAKERY    /    BASE  100 G", 21, Gold);
            Box(760, 222, 388, 4, Line);
            Sprite(coin, 792, 259, 3);
            Text(936, 287, Price + " G", 46, Cream);
            Text(1080, 287, markup.ToString("+0;-0;0") + "%", 28, accent);
            float knob = Track.x + (markup + 10) * Track.width / 35;
            Box(768, 352, 372, 24, Ink);
            Box(772, 356, 364, 16, Line);
            Box(772, 356, knob - 772, 16, accent);
            Box(872, 348, 8, 32, Cream);
            Panel(new Rect(knob - 16, 340, 32, 44), Gold, Cream);
            Text(788, 410, "-10%", 23, Soft);
            Text(1114, 410, "+25%", 23, Soft);
            Button(Offer, sold ? "New round" : "Make offer", sold ? Mint : Gold);
            Text(954, 588, sold ? "Till   /   " + gold + " Gold" : "Drag or use arrows    /    Space to offer", 20, sold ? Mint : Soft);
            if (pop > 0)
            {
                float y = 186 + pop * 44;
                Panel(new Rect(460, y, 226, 70), Ink, Gold);
                Text(573, y + 35, "+" + gold + " Gold", 32, Gold);
            }
        }
    }
}
