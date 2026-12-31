using UnityEngine;
using static SmallHours.Bistro.View;

namespace SmallHours.Bistro
{
    public sealed class Bistro : MonoBehaviour
    {
        public Texture2D room, chef, smile, board, knife, pan, plate, toast, coin;
        const float SweetMin = .38f;
        const float SweetMax = .62f;
        const float SweepSeconds = 1.6f;
        const int BaseGold = 12;
        const int ComboTip = 4;

        enum Step { Chop, Sizzle, Serve, Sold }
        static readonly Rect Action = new(796, 497, 430, 78);
        static readonly Rect Reset = new(796, 592, 430, 65);
        Step step;
        int chops, combo, gold, payout;
        float clock, sweep, miss, pop, cut;
        float Needle => Mathf.PingPong(sweep / SweepSeconds, 1);
        bool Sweet => Needle >= SweetMin && Needle <= SweetMax;

        void NextOrder()
        {
            step = Step.Chop;
            chops = payout = 0;
            miss = sweep = pop = cut = 0;
        }

        void Advance()
        {
            switch (step)
            {
                case Step.Chop:
                    cut = .23f;
                    if (++chops == 3) step = Step.Sizzle;
                    break;
                case Step.Sizzle:
                    if (Sweet) step = Step.Serve;
                    else
                    {
                        combo = 0;
                        miss = .85f;
                    }
                    break;
                case Step.Serve:
                    combo = Mathf.Min(combo + 1, 3);
                    payout = BaseGold + (combo - 1) * ComboTip;
                    gold += payout;
                    pop = 1.8f;
                    step = Step.Sold;
                    break;
                case Step.Sold:
                    NextOrder();
                    break;
            }
        }

        void Update()
        {
            float dt = Time.deltaTime;
            clock += dt;
            miss = Mathf.Max(0, miss - dt);
            cut = Mathf.Max(0, cut - dt);
            pop = Mathf.Max(0, pop - dt);
            if (Press("r") || (Click && Reset.Contains(Pointer)))
            {
                gold = combo = 0;
                NextOrder();
            }
            else if (Press("space") || (Click && Action.Contains(Pointer))) Advance();
            else if (step == Step.Sizzle) sweep += dt;
        }

        string Hint => step switch {
            Step.Chop => "Chop the loaf three times",
            Step.Sizzle => miss > 0 && !Sweet ? "Miss! Try green again" : "Tap Sizzle inside green",
            Step.Serve => "Golden! Serve the toast",
            _ => $"Honey Toast    +{payout} Gold"
        };
        string Label => step switch {
            Step.Chop => $"Chop    {chops} / 3",
            Step.Sizzle => "Sizzle",
            Step.Serve => "Serve Honey Toast",
            _ => "Next order"
        };

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint) return;
            Begin(room);
            bool sold = step == Step.Sold;
            bool cooking = step == Step.Sizzle;
            Sprite(step >= Step.Serve ? smile : chef, 160, 14 + 5 * Mathf.Sin(clock * 3));
            if (step == Step.Chop)
            {
                Sprite(board, 132, 410);
                Sprite(knife, 210 + 90 * chops, 354 + 70 * Mathf.Sin(cut * 13.65f));
            }
            else
            {
                if (cooking) Sprite(pan, 124, 404);
                else Sprite(plate, 132, 410);
                Sprite(toast, 214, 359 + (cooking ? 8 * Mathf.Sin(clock * 12) : 0));
                for (int i = 0; i < 12; i++)
                {
                    float t = (i * .32f + clock * .94f) % 1;
                    float x = 376 + (i % 2 == 0 ? -1 : 1) * (139 + (i * 27 % 86)) + 10 * Mathf.Sin(8 * t);
                    float y = 520 - 164 * t;
                    Box(x, y, 8, 18, Cream);
                    Box(x - 5, y + 5, 18, 7, Gold);
                }
            }
            if (pop > 0)
            {
                float y = 410 - (1.8f - pop) * 62;
                Panel(new Rect(454, y, 285, 72), Plum, Gold);
                Sprite(coin, 474, y + 15, 2);
                Text(616, y + 36, $"+{payout} Gold", 34, Gold);
            }
            Panel(new Rect(766, 28, 490, 658), Plum, Gold);
            Text(1011, 67, "10    /    COZY BISTRO", 22, Gold);
            Text(1011, 119, "Honey Toast", 48, Cream);
            Box(800, 163, 422, 4, Line);
            Sprite(coin, 807, 184, 2);
            Text(925, 204, $"{gold} G", 32, Gold);
            Text(1124, 204, $"Combo  x{combo}", 28, Mint);
            for (int i = 0; i < 3; i++)
            {
                Color face = i < (int)step ? Mint : i == (int)step ? Gold : Line;
                Panel(new Rect(794 + i * 146, 260, 142, 66), face, face);
                Text(865 + i * 146, 293, i == 0 ? "Chop" : i == 1 ? "Pan" : "Serve", 25, i <= (int)step ? Ink : Soft);
            }
            Text(1011, 369, Hint, 28, sold ? Gold : Cream);
            Box(794, 405, 434, 52, Ink);
            if (cooking)
            {
                Box(800, 411, 422, 40, Rose);
                Box(800 + 422 * SweetMin, 411, 422 * (SweetMax - SweetMin), 40, Mint);
                Box(791 + 422 * Needle, 395, 18, 72, Ink);
                Box(795 + 422 * Needle, 399, 10, 64, Cream);
            }
            else for (int i = 0; i < chops; i++) Box(800 + i * 142, 411, 138, 40, sold ? Gold : Mint);
            Button(Action, Label, cooking && !Sweet ? Gold : Mint);
            Button(Reset, "Reset", Cream);
        }
    }
}
