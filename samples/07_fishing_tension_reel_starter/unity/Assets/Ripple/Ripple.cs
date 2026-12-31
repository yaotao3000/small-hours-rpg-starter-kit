using UnityEngine;
using static SmallHours.Ripple.View;

namespace SmallHours.Ripple
{
    public sealed class Ripple : MonoBehaviour
    {
        public Texture2D lake, bobber, trout;
        enum Phase { Ready, Cast, Strike, Reel, Caught, Lost }
        const float Low = .33f, High = .72f, CastTime = .55f;
        Phase phase;
        float elapsed, tension, velocity, progress, danger;
        string loss;

        void Enter(Phase next)
        {
            phase = next;
            elapsed = 0;
            if (phase != Phase.Cast) return;
            tension = .45f;
            velocity = progress = danger = 0;
        }

        void Update()
        {
            if (Press("r")) Enter(Phase.Ready);
            if (!Click && !Press("space")) return;
            switch (phase)
            {
                case Phase.Ready:
                case Phase.Caught:
                case Phase.Lost: Enter(Phase.Cast); break;
                case Phase.Strike: Enter(Phase.Reel); break;
            }
        }

        // Semi-implicit Euler integration at the physics tick, independent of rendering.
        void FixedUpdate()
        {
            float dt = Time.fixedDeltaTime;
            elapsed += dt;
            if (phase == Phase.Cast && elapsed >= 1.6f) Enter(Phase.Strike);
            else if (phase == Phase.Strike && elapsed >= 2.2f)
            {
                loss = "Missed the bite";
                Enter(Phase.Lost);
            }
            else if (phase == Phase.Reel)
            {
                float target = Held || SpaceDown ? .94f : .1f;
                target += .09f * Mathf.Sin(4 * elapsed) + .05f * Mathf.Sin(7 * elapsed);
                velocity += (18 * (target - tension) - 7 * velocity) * dt;
                tension = Mathf.Clamp01(tension + velocity * dt);
                bool green = tension >= Low && tension <= High;
                progress = Mathf.Clamp01(progress + (green ? dt / 4 : -dt * .06f));
                bool extreme = tension < .2f || tension > .84f;
                danger = Mathf.Max(0, danger + dt * (extreme ? 1 : -2));
                if (danger >= 1.1f)
                {
                    loss = tension > High ? "Line snapped" : "Slack line";
                    Enter(Phase.Lost);
                }
                else if (progress >= 1) Enter(Phase.Caught);
            }
        }

        static void Strand(Vector2 a, Vector2 b, int width, Color color)
        {
            int steps = Mathf.CeilToInt(Vector2.Distance(a, b) / 3);
            for (int i = 0; i < steps; i++)
            {
                Vector2 pt = Vector2.Lerp(a, b, (float)i / steps);
                Box(Mathf.Round(pt.x / 4) * 4, Mathf.Round(pt.y / 4) * 4, width, width, color);
            }
        }

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint) return;
            Begin(lake);
            bool active = phase == Phase.Reel, striking = phase == Phase.Strike;
            Vector2 tip = new(500, 242 + (active ? tension * 112 : 0));
            Vector2 water = new(792, 432 + Mathf.Sin(elapsed * 5) * 6);
            if (active) water.x += Mathf.Sin(elapsed * 3.5f) * 100;
            Vector2 pos = water;
            if (phase == Phase.Cast)
            {
                float t = Mathf.Min(1, elapsed / CastTime);
                pos = Vector2.Lerp(tip + Vector2.up * 54, water, t);
                pos.y -= 162 * Mathf.Sin(t * Mathf.PI);
            }
            else if (striking) pos.y += 16 + 10 * Mathf.Sin(elapsed * 15);
            else if (!active) pos = tip + Vector2.up * 80;

            Vector2 hilt = new(102, 592);
            Strand(hilt, tip, 12, Ink);
            Strand(hilt, tip, 6, Gold);
            Strand(hilt, Vector2.Lerp(hilt, tip, .24f), 20, Ink);
            Strand(hilt, Vector2.Lerp(hilt, tip, .24f), 12, new Color32(201, 100, 72, 255));
            Panel(new Rect(172, 520, 44, 44), Plum, Gold);
            Strand(tip + Vector2.one * 6, pos - Vector2.up * 44, 4, Cream);
            if (active || striking || (phase == Phase.Cast && elapsed >= CastTime))
            {
                for (int i = 0; i < 3; i++)
                {
                    float w = 16 + (elapsed * 68 + 24 * i) % 72;
                    Box(water.x - w, 436 + w * .22f, w * .7f, 4, Cream);
                    Box(water.x + w * .3f, 436 + w * .22f, w * .7f, 4, Cream);
                }
            }
            Sprite(bobber, pos.x - 32, pos.y - 56);
            if (striking)
            {
                Panel(new Rect(pos.x - 36, pos.y - 167, 72, 90), Rose, Cream);
                Text(pos.x, pos.y - 122, "!", 62, Ink);
            }
            if (phase == Phase.Caught)
            {
                Panel(new Rect(394, 99, 492, 492), Plum, Gold);
                Text(640, 157, "CATCH   /   PETAL LAKE", 23, Gold);
                Sprite(trout, 460, 192);
                Text(640, 395, "Sakura Trout", 47, Cream);
                Text(640, 457, "32 cm     /     0.48 kg", 25, Mint);
                Button(new Rect(476, 492, 328, 66), "Cast again", Gold);
            }
            else if (active) DrawGauge();
            else
            {
                string cue = phase switch {
                    Phase.Cast => "Wait for the bite...",
                    Phase.Strike => "Hook now!   /   Click or Space",
                    Phase.Lost => loss + "   /   Click to recast",
                    _ => "Cast   /   Click or Space"
                };
                Panel(new Rect(360, 580, 560, 92), Plum, striking ? Rose : Gold);
                Text(640, 626, cue, 29, striking ? Gold : Cream);
            }
        }

        void DrawGauge()
        {
            Panel(new Rect(284, 496, 712, 192), Plum, Cream);
            Text(418, 535, "LINE TENSION", 21, Gold);
            string hint = tension < Low ? "Hold to reel in!" : tension > High ?
                "Release to ease off!" : "Hold & release to stay in green";
            Text(762, 535, hint, 22, danger > 0 ? Rose : Cream);
            Box(332, 566, 616, 44, Ink);
            Box(340, 574, 600, 28, Rose);
            Box(340 + 600 * Low, 574, 600 * (High - Low), 28, Mint);
            float marker = 340 + 600 * tension;
            Box(marker - 10, 558, 20, 60, Ink);
            Box(marker - 6, 562, 12, 52, Cream);
            Text(402, 649, $"Catch   {(int)(progress * 100)}%", 21, Mint);
            Box(498, 638, 442, 19, Ink);
            Box(502, 642, 434 * progress, 11, Mint);
        }
    }
}
