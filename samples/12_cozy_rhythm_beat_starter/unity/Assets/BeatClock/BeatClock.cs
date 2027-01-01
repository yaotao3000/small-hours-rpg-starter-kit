using System;
using UnityEngine;
using static SmallHours.BeatClock.View;

namespace SmallHours.BeatClock
{
    public sealed class BeatClock : MonoBehaviour
    {
        public Texture2D stage, face, smile, coat, tail, lute, cap, paw, note;
        const int BPM = 108;
        const int PerfectMs = 45;
        const int GoodMs = 95;
        const int FeverStep = 4;
        const double BeatMs = 60000.0 / BPM;
        static readonly int[] Chart = {
            0,1,2,3, 2,1,0,2, 1,3,0,2,
            3,2,1,0, 1,2,0,3, 2,1,2,3
        };
        static readonly string[] Keys = { "d", "f", "j", "k" };
        static readonly Color32[] Colors = { Mint, Gold, Rose, Blue };
        static readonly Rect Play = new(40, 608, 505, 67);
        static readonly Rect Slider = new(665, 631, 540, 47);
        const int LineY = 465;
        static float Center(int i) => 741 + 130 * i;
        static double Due(int index) => (index + 4) * BeatMs;

        double epoch, elapsed;
        bool running, finished, sliding;
        int offset, index, combo, best, score, perfect, good, miss;
        string result = "";
        float flash;
        int struck = -1;
        int Fever => Mathf.Min(4, 1 + combo / FeverStep);
        int Accuracy => (perfect * 100 + good * 60) / Chart.Length;
        string Rank => Accuracy >= 95 ? "S" : Accuracy >= 85 ? "A" : Accuracy >= 70 ? "B" : "C";

        void StartRound()
        {
            epoch = Time.timeAsDouble;
            elapsed = index = score = perfect = good = miss = combo = best = 0;
            result = "";
            flash = 0;
            running = true;
            finished = sliding = false;
        }

        // Keep note positions on the original grid. Positive offset forgives a late press.
        void Judge(int lane, int errorMs)
        {
            struck = Chart[index];
            flash = .38f;
            if (lane != struck || errorMs > GoodMs)
            {
                result = "Miss";
                miss++;
                combo = 0;
            }
            else
            {
                combo++;
                best = Mathf.Max(combo, best);
                if (errorMs <= PerfectMs) { result = "Perfect"; perfect++; score += 100 * Fever; }
                else { result = "Good"; good++; score += 60 * Fever; }
            }
            if (++index == Chart.Length) { finished = true; running = false; }
        }

        void OnApplicationFocus(bool focused) { if (!focused) sliding = false; }
        void Update()
        {
            flash = Mathf.Max(0, flash - Time.deltaTime);
            var p = Pointer;
            if (Press("r") || (Click && Play.Contains(p)) || (!running && Press("space")))
            {
                StartRound();
                return;
            }
            if (!running)
            {
                if (Click) sliding = Slider.Contains(p);
                if (!Held) sliding = false;
                if (sliding) offset = Mathf.Clamp(Mathf.RoundToInt((p.x - 935) * .6f), -150, 150);
                if (Press("leftArrow")) offset = Mathf.Max(-150, offset - 1);
                if (Press("rightArrow")) offset = Mathf.Min(150, offset + 1);
                return;
            }
            elapsed = (Time.timeAsDouble - epoch) * 1000.0;
            int pressed = -1;
            for (int i = 0; i < 4; i++)
                if (Press(Keys[i]) || (Click && new Rect(Center(i)-64, 115, 128, 448).Contains(p))) pressed = i;

            // A slow frame can cross several deadlines. Consume every expired note once.
            while (running)
            {
                int delta = (int)Math.Round(elapsed - offset - Due(index), MidpointRounding.AwayFromZero);
                if (delta > GoodMs) { Judge(-1, delta); continue; }
                if (pressed >= 0 && delta >= -GoodMs) Judge(pressed, Math.Abs(delta));
                break;
            }
        }

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint) return;
            Begin(stage);
            float beat = (float)((running ? elapsed : Time.timeAsDouble * 1000) / BeatMs);
            DrawBard(beat);
            Panel(new Rect(32, 25, 521, 88), Plum, Gold);
            Text(293, 69, "12    /    BEAT CLOCK     " + BPM + " BPM", 27, Cream);
            Button(Play, running ? "Restart   [R]" : finished ? "Play again   [Space]" : "Start   [Space]", Gold);
            Panel(new Rect(604, 25, 646, 660), Plum, Gold);
            Text(745, 71, score.ToString("D5") + " pts", 29, Cream);
            Text(942, 71, "Combo " + combo, 25, Mint);
            Text(1122, 71, "Fever x" + Fever, 27, Gold);
            Box(652, 103, 546, 6, Ink);
            Box(652, 103, 546f * index / Chart.Length, 6, Gold);
            if (!finished) DrawTrack(beat);
            else
            {
                Text(927, 195, "Rank  " + Rank, 79, Gold);
                Text(927, 290, Accuracy + "%    /    Best combo " + best, 33, Cream);
                for (int i = 0; i < 3; i++)
                {
                    Text(926, 362 + 61 * i, i == 0 ? "Perfect   " + perfect : i == 1 ? "Good   " + good : "Miss   " + miss,
                        32, i == 0 ? Mint : i == 1 ? Gold : Rose);
                }
            }
            Text(935, 599, "Offset   " + (offset > 0 ? "+" : "") + offset + " ms    /    " +
                (running ? "Locked" : "Drag or use arrows"), 23, running ? Soft : Cream);
            Box(685, 649, 500, 9, Ink);
            Box(933, 640, 4, 27, Soft);
            Box(925 + offset / .6f, 636, 20, 34, running ? Soft : Mint);
        }

        void DrawTrack(float beat)
        {
            for (int i = 0; i < 4; i++)
            {
                float x = Center(i);
                Box(x - 62, 123, 124, 388, Ink);
                bool lit = flash > 0 && struck == i;
                Panel(new Rect(x - 63, 504, 126, 60), lit ? Cream : Colors[i], Colors[i]);
                Text(x, 534, Keys[i].ToUpperInvariant(), 31, Ink);
            }
            Box(654, LineY - 3, 544, 6, Gold);
            if (beat % 1f < .15f) Box(654, LineY - 6, 544, 12, Cream);
            for (int j = index; j < Chart.Length; j++)
            {
                float y = LineY - (float)((Due(j) - elapsed) / BeatMs) * 80;
                if (y < 139) break;
                int lane = Chart[j];
                Panel(new Rect(Center(lane)-55, y-16, 110, 32), Colors[lane], Cream);
            }
            string cue = !running ? "Tap D F J K on the line" : result != "" ? result :
                elapsed < Due(0) ? "Ready   " + Math.Ceiling(4 - elapsed / BeatMs) : "";
            if (cue == "") return;
            Panel(new Rect(47, 516, 490, 70), Plum, Gold);
            Text(292, 550, cue, !running ? 32 : 38, !running || result == "" ? Cream :
                result == "Perfect" ? Mint : result == "Good" ? Gold : Rose);
        }

        void DrawBard(float beat)
        {
            float phase = beat * Mathf.PI;
            float x = 292 + 23 * Mathf.Sin(phase);
            float y = 180 - Mathf.Abs(Mathf.Sin(phase)) * 25;
            Sprite(tail, x - 219 + 14 * Mathf.Sin(phase * 2), y + 129, 4);
            Sprite(coat, x - 164, y + 215);
            Sprite((flash > 0 && result != "Miss") || beat % 4 < .22f ? smile : face, x - 168, y, 3.5f);
            Sprite(cap, x - 138, y - 33, 3.5f);
            Sprite(lute, x - 125, y + 221, 3.6f);
            Sprite(paw, x - 114, y + 271 + Mathf.Sin(phase * 2) * 19, 3);
            Sprite(paw, x + 80, y + 266, 2.65f);
            for (int i = 0; i < 2; i++)
                Sprite(note, 54 + 416 * i, 338 - (beat + i) % 2 * 86, 3);
        }
    }
}
