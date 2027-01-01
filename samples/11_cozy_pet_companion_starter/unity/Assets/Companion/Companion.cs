using UnityEngine;
using static SmallHours.Companion.View;

namespace SmallHours.Companion
{
    public sealed class Companion : MonoBehaviour
    {
        public Texture2D room, face, smile, body, tail, hat, brush, food, ball, heart;
        const int HatXP = 100;
        const int FeedXP = 30;
        const int BrushXP = 30;
        const int FetchXP = 40;
        const float SwipePixels = 200f;
        const float FetchTime = 2.4f;

        static readonly Rect ResetButton = new(799, 597, 421, 61);
        static readonly Rect Fur = new(207, 227, 342, 290);
        static Rect Action(int i) => new(799, 239 + i * 88, 421, 76);
        enum Mode { Rest, Eat, Brush, Fetch }
        Mode mode;
        int xp, reward;
        bool dragging;
        float clock, elapsed, startX, stroke, joy;
        Vector2 cursor;
        bool Dressed => xp >= HatXP;

        void Bond(int points)
        {
            reward = Mathf.Min(points, HatXP - xp);
            xp += reward;
            joy = 1.6f;
        }

        void CancelStroke() { dragging = false; stroke = 0; }
        void OnApplicationFocus(bool focused) { if (!focused) CancelStroke(); }

        void Update()
        {
            float dt = Time.deltaTime;
            clock += dt;
            elapsed += dt;
            joy = Mathf.Max(0, joy - dt);
            cursor = Pointer;
            if ((Click && ResetButton.Contains(cursor)) || Press("r"))
            {
                mode = Mode.Rest;
                xp = reward = 0;
                clock = elapsed = joy = 0;
                CancelStroke();
                return;
            }
            if (mode == Mode.Fetch && elapsed >= FetchTime)
            {
                mode = Mode.Rest;
                Bond(FetchXP); // Credit the return, never the throw.
            }
            if (mode == Mode.Eat && elapsed >= 1.2f) mode = Mode.Rest;
            if (mode == Mode.Fetch || mode == Mode.Eat) return;

            if (Click)
            {
                if (Action(0).Contains(cursor)) { mode = Mode.Eat; elapsed = 0; Bond(FeedXP); }
                else if (Action(1).Contains(cursor)) mode = Mode.Brush;
                else if (Action(2).Contains(cursor)) { mode = Mode.Fetch; elapsed = joy = 0; }
                else if (mode == Mode.Brush && Fur.Contains(cursor))
                {
                    startX = cursor.x;
                    dragging = true;
                }
            }
            if (!dragging) return;
            if (!Held || !Fur.Contains(cursor)) { CancelStroke(); return; }
            stroke = Mathf.Clamp01(Mathf.Abs(cursor.x - startX) / SwipePixels);
            if (stroke < 1) return;
            CancelStroke();
            mode = Mode.Rest;
            Bond(BrushXP);
        }

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint) return;
            Begin(room);
            DrawMochi();
            Panel(new Rect(767, 27, 485, 658), Plum, Gold);
            Text(1010, 70, "11    /    PET COMPANION", 23, Gold);
            Text(1010, 119, "Mochi   ·   Lv " + (Dressed ? 2 : 1), 41, Cream);
            Sprite(heart, 807, 153, 2);
            Text(933, 168, "Heart Bond", 25, Rose);
            Text(1129, 168, xp + " / " + HatXP + " XP", 24, Cream);
            Box(805, 194, 410, 22, Ink);
            Box(805, 194, 410f * xp / HatXP, 22, Rose);
            bool ready = mode == Mode.Rest || mode == Mode.Brush;
            for (int i = 0; i < 3; i++)
            {
                var r = Action(i);
                Button(r, i == 0 ? "Feed" : i == 1 ? "Brush" : "Toss ball",
                    i == 0 ? Mint : i == 1 ? Gold : Blue, ready);
                var icon = i == 0 ? food : i == 1 ? brush : ball;
                float scale = i == 0 ? 1.8f : i == 1 ? 1.55f : 2.6f;
                Sprite(icon, 861 - icon.width * scale / 2, r.center.y - icon.height * scale / 2, scale);
                Text(1152, r.center.y, "+" + (i == 0 ? FeedXP : i == 1 ? BrushXP : FetchXP), 24, ready ? Ink : Soft);
            }
            string hint = mode switch {
                Mode.Brush => "Swipe across Mochi",
                Mode.Fetch => elapsed < 1.35f ? "Go get it!" : "Bring it back!",
                Mode.Eat => "Salmon bites!",
                _ => joy > 0 && reward > 0 ? "+" + reward + " Heart Bond" : "Pick a care action"
            };
            Text(1010, 527, hint, 29, Mint);
            Text(1010, 566, Dressed ? "Sun hat unlocked!" : "Lv 2 unlocks a sun hat", 23, Dressed ? Gold : Soft);
            Button(ResetButton, "Reset", Cream);
        }

        void DrawMochi()
        {
            bool eating = mode == Mode.Eat;
            bool fetching = mode == Mode.Fetch;
            float t = fetching ? elapsed / FetchTime : 0;
            float run = Mathf.SmoothStep(0, 1, 1 - Mathf.Abs(t - .58f) / .42f);
            float x = 378 + 124 * run;
            float hop = Mathf.Abs(Mathf.Sin(t * 6 * Mathf.PI)) * 49;
            float y = 175 - hop + 5 * Mathf.Sin(clock * 3);
            if (eating) y += 23 * (1 - Mathf.Cos(elapsed * Mathf.PI * 5));
            Sprite(tail, x + 67 + 11 * Mathf.Sin(clock * 4), 303 - hop);
            Sprite(body, x - 140, 357 - hop);
            bool happy = joy > 0 || dragging || clock % 3.7f < .13f;
            Sprite(happy ? smile : face, x - 192, y);
            if (Dressed) Sprite(hat, x - 124, y - 36);
            if (eating) Sprite(food, x - 76, 470);
            if (fetching)
            {
                float flight = Mathf.Clamp01(t / .58f);
                float bx = t < .58f ? 88 + 414 * flight : x;
                float by = t < .58f ? 515 - 296 * Mathf.Sin(flight * Mathf.PI) - 106 * flight : y + 249;
                Sprite(ball, bx - 40, by - 40);
            }
            if (mode == Mode.Brush)
            {
                Panel(new Rect(188, 579, 380, 68), Plum, Gold);
                Text(378, 606, "Cheek to cheek", 25, Cream);
                Box(210, 626, 336 * stroke, 9, Mint);
                Sprite(brush, dragging ? cursor.x - 48 : 233, dragging ? cursor.y - 30 : 316, 3);
            }
            if (joy > 0)
                for (int i = 0; i < 3; i++)
                    Sprite(heart, 113 + i * 210 + 16 * Mathf.Sin(clock * 5 + i),
                        57 + joy * 76 - (i == 1 ? 80 : 0), 3);
        }
    }
}
