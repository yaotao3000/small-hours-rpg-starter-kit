using UnityEngine;
using static SmallHours.Cauldron.View;

namespace SmallHours.Cauldron
{
    public sealed class Cauldron : MonoBehaviour
    {
        public Texture2D room, elixir, spoon, bottle, mint, cap, rose;
        const float CrushSeconds = 1.4f;
        const float Turns = 1f;
        static readonly Color Finish = new Color32(74, 255, 173, 255);

        static readonly Rect Crush = new(796, 328, 210, 68);
        static readonly Rect Heat = new(1016, 328, 210, 68);
        static readonly Rect Brew = new(796, 519, 430, 70);
        static readonly Rect Reset = new(796, 600, 430, 58);
        static Rect Tile(int i) => new(796 + 146 * i, 132, 138, 116);
        readonly string[] names = { "Mint", "Sun cap", "Rose" };
        readonly bool[] chosen = new bool[3];
        bool hot, crushing, tracking, bottled;
        float fine, blend, angle, arc, clock;
        bool Full => chosen[0] && chosen[1] && chosen[2];
        bool Ready => hot && Full && fine >= 1 && blend >= 1;

        void ClearMix()
        {
            hot = tracking = crushing = bottled = false;
            arc = fine = blend = 0;
        }

        // T771's shortest arc in the elliptical pool. A jump or the hub breaks the stroke.
        void Stir(Vector2 point)
        {
            Vector2 p = (point - new Vector2(376, 352)) / new Vector2(216, 88);
            if (p.sqrMagnitude < .035f || p.sqrMagnitude > 1.7f)
            {
                tracking = false;
                return;
            }
            float next = Mathf.Atan2(p.y, p.x) * Mathf.Rad2Deg;
            float delta = Mathf.DeltaAngle(angle, next);
            if (tracking && Mathf.Abs(delta) < 86) arc += delta;
            blend = Mathf.Clamp01(Mathf.Abs(arc) / (360 * Turns));
            angle = next;
            tracking = true;
        }

        void Update()
        {
            clock += Time.deltaTime;
            if (Press("r") || (Click && Reset.Contains(Pointer)))
            {
                System.Array.Clear(chosen, 0, 3);
                ClearMix();
                return;
            }
            if (bottled) return;
            if (Click)
            {
                for (int i = 0; i < 3; i++)
                    if (Tile(i).Contains(Pointer))
                    {
                        chosen[i] = !chosen[i];
                        ClearMix();
                    }
                crushing = Crush.Contains(Pointer);
            }
            if (!Held) tracking = crushing = false;
            if (Full && (crushing || SpaceDown))
                fine = Mathf.Min(1, fine + Time.deltaTime / CrushSeconds);
            if (Press("h") || (Click && Heat.Contains(Pointer))) hot = !hot;
            if (Full && fine >= 1 && hot && Held && !crushing && blend < 1)
                Stir(Pointer);
            else tracking = false;
            if (Ready && ((Click && Brew.Contains(Pointer)) || Press("b"))) bottled = true;
        }

        string Hint => bottled ? "Masterwork" : !Full ? "Pick all three ingredients" :
            fine < 1 ? "Hold Crush until fine" : !hot ? "Turn on the heat" :
            blend < 1 ? "Drag a circle in the potion" : "Ready to bottle";

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint) return;
            Begin(room);
            Color liquid = new Color32(135, 157, 255, 255);
            if (chosen[0]) liquid = Color.Lerp(liquid, Mint, .45f);
            if (chosen[1]) liquid = Color.Lerp(liquid, Gold, .35f);
            if (chosen[2]) liquid = Color.Lerp(liquid, new Color32(255, 112, 221, 255), .8f);
            GUI.color = Color.Lerp(liquid, Finish, blend);
            Sprite(elixir, 160, 264);
            GUI.color = Color.white;
            if (hot)
                for (int i = 0; i < 9; i++)
                {
                    float flame = 25 + 12 * Mathf.Sin(clock * 10 + i * 4);
                    Box(280 + i * 22, 655 - flame, 20, flame, Rose);
                    Box(284 + i * 22, 664 - flame, 12, flame - 11, Gold);
                }
            for (int i = 0; i < 16; i++)
            {
                float t = (i * .381f + clock * (hot ? .75f : .22f)) % 1;
                float x = 376 + 172 * Mathf.Sin(i * 9 + t * .5f);
                float y = 367 - 112 * t + 29 * Mathf.Cos(i * 7);
                float size = 4 + 9 * (1 - t);
                Box(x, y, size, size, i % 2 == 0 ? Cream : Blue);
                if (blend > .5f) Box(x - 4, y + 3, size + 8, 4, Cream);
            }
            float a = tracking ? angle * Mathf.Deg2Rad : clock * .9f;
            Sprite(spoon, 360 + 133 * Mathf.Cos(a), 160 + 52 * Mathf.Sin(a));
            if (bottled)
            {
                Sprite(bottle, 228, 130 + 10 * Mathf.Sin(clock * 3));
                Panel(new Rect(137, 477, 478, 84), Plum, Gold);
                Text(376, 519, "MASTERWORK", 42, Gold);
            }
            Panel(new Rect(766, 28, 490, 658), Plum, Gold);
            Text(1011, 63, "09    /    COZY ALCHEMY", 21, Gold);
            Text(1011, 103, "Meadow Heart", 40, Cream);
            for (int i = 0; i < 3; i++)
            {
                Rect r = Tile(i);
                Panel(r, chosen[i] ? Mint : Ink, r.Contains(Pointer) ? Cream : chosen[i] ? Mint : Line);
                Sprite(i == 0 ? mint : i == 1 ? cap : rose, r.center.x - 33, 143, 3);
                Text(r.center.x, 221, names[i], 22, chosen[i] ? Ink : Cream);
            }
            Text(1011, 275, $"Fineness    {Mathf.FloorToInt(fine * 100)}%", 23, Cream);
            Box(800, 296, 422, 18, Ink);
            Box(800, 296, fine * 422, 18, Gold);
            Button(Crush, "Hold Crush", Gold, Full && fine < 1);
            Button(Heat, hot ? "Heat   ON" : "Heat   OFF", hot ? Rose : Blue, !bottled);
            Text(1011, 428, $"Stir    {Mathf.FloorToInt(blend * 100)}%", 23, Cream);
            Box(800, 450, 422, 18, Ink);
            Box(800, 450, blend * 422, 18, Mint);
            Text(1011, 492, Hint, 25, bottled ? Gold : Mint);
            Button(Brew, bottled ? "Bottled!" : "Brew Meadow Heart", Mint, Ready && !bottled);
            Button(Reset, "Reset", Cream);
        }
    }
}
