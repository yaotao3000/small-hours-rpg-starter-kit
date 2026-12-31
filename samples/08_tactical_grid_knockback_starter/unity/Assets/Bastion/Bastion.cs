using System.Collections.Generic;
using UnityEngine;
using static SmallHours.Bastion.View;

namespace SmallHours.Bastion
{
    public sealed class Bastion : MonoBehaviour
    {
        public Texture2D ruins, knight, imp, stone, buckler;
        const int Steps = 4, Cell = 112;
        static readonly Vector2Int StartCell = new(1, 3), Target = new(3, 2), Suggested = new(2, 2);
        static readonly HashSet<Vector2Int> Rocks = new() { new(1, 2), new(2, 0), new(4, 4) };
        static readonly Vector2Int[] Directions = {
            Vector2Int.right, Vector2Int.down, Vector2Int.left, Vector2Int.up
        };
        static readonly Vector2 Origin = new(136, 80);
        static readonly Rect Bash = new(786, 428, 360, 72), Undo = new(786, 520, 360, 68);
        readonly Dictionary<Vector2Int, List<Vector2Int>> routes = new();
        Vector2Int hero = StartCell, enemy = Target, hover;
        int hp = 12;
        float impact;

        void Awake()
        {
            for (int x = 0; x < 5; x++)
                for (int y = 0; y < 5; y++)
                {
                    var cell = new Vector2Int(x, y);
                    var route = PathTo(cell);
                    if (route.Count > 0 && route.Count <= Steps) routes[cell] = route;
                }
        }

        bool Free(Vector2Int cell) => cell.x >= 0 && cell.x < 5 && cell.y >= 0 && cell.y < 5 &&
            cell != enemy && !Rocks.Contains(cell);

        static int Distance(Vector2Int a, Vector2Int b) => Mathf.Abs(a.x - b.x) + Mathf.Abs(a.y - b.y);

        // A* with unit edges. Return the steps in order, excluding the starting cell.
        List<Vector2Int> PathTo(Vector2Int goal)
        {
            var frontier = new List<Vector2Int> { StartCell };
            var cost = new Dictionary<Vector2Int, int> { [StartCell] = 0 };
            var parent = new Dictionary<Vector2Int, Vector2Int>();
            var path = new List<Vector2Int>();
            int Score(Vector2Int cell) => cost[cell] + Distance(cell, goal);
            while (frontier.Count > 0)
            {
                var best = frontier[0];
                foreach (var cell in frontier)
                    if (Score(cell) < Score(best)) best = cell;
                frontier.Remove(best);
                if (best == goal)
                {
                    while (best != StartCell)
                    {
                        path.Add(best);
                        best = parent[best];
                    }
                    path.Reverse();
                    break;
                }
                foreach (var direction in Directions)
                {
                    var next = best + direction;
                    int steps = cost[best] + 1;
                    if (!Free(next) || (cost.TryGetValue(next, out int old) && steps >= old)) continue;
                    cost[next] = steps;
                    parent[next] = best;
                    if (!frontier.Contains(next)) frontier.Add(next);
                }
            }
            return path;
        }

        bool CanBash(Vector2Int from) =>
            hp == 12 && Distance(from, enemy) == 1 && Free(enemy + (enemy - from));

        void Update()
        {
            impact = Mathf.Max(0, impact - Time.deltaTime);
            hover = Vector2Int.FloorToInt((Pointer - Origin) / Cell);
            bool action = Press("space") || (Click && Bash.Contains(Pointer));
            if (Press("u") || Press("r") || (Click && Undo.Contains(Pointer)))
            {
                hero = StartCell;
                enemy = Target;
                hp = 12;
                impact = 0;
            }
            else if (hero == StartCell)
            {
                if (Click && routes.ContainsKey(hover)) hero = hover;
                else if (action && routes.ContainsKey(Suggested)) hero = Suggested;
            }
            else if ((action || (Click && hover == enemy)) && CanBash(hero))
            {
                enemy += enemy - hero;
                hp -= 6;
                impact = .32f;
            }
        }

        static Vector2 At(Vector2Int cell) => Origin + (Vector2)cell * Cell;
        static void Tile(Vector2Int cell, Color fill, Color edge)
        {
            Vector2 p = At(cell) + Vector2.right * 4;
            Box(p.x, p.y, 104, 104, fill);
            Box(p.x, p.y, 104, 6, edge);
            Box(p.x, p.y + 98, 104, 6, edge);
            Box(p.x, p.y, 6, 104, edge);
            Box(p.x + 98, p.y, 6, 104, edge);
        }

        void Preview(Vector2Int from)
        {
            var direction = enemy - from;
            var landing = enemy + direction;
            Tile(landing, new Color32(112, 47, 66, 201), Gold);
            Vector2 tip = At(landing) + new Vector2(52, 48);
            Vector2 axis = (Vector2)direction * 4;
            Vector2 side = new(-axis.y, axis.x);
            void Dot(Vector2 pt) => Box(pt.x, pt.y, 10, 10, Gold);
            for (int i = -13; i < 5; i++) Dot(tip + axis * i);
            for (int i = 0; i < 7; i++)
            {
                Dot(tip + axis * (5 - i) + side * i);
                Dot(tip + axis * (5 - i) - side * i);
            }
        }

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint) return;
            Begin(ruins);
            bool moved = hero != StartCell, done = hp < 12;
            Vector2Int focus = moved ? hero : routes.ContainsKey(hover) ? hover : Suggested;
            bool aimed = CanBash(focus), ready = moved && aimed;
            foreach (var cell in Rocks) Sprite(stone, At(cell).x, At(cell).y);
            if (!moved)
            {
                foreach (var cell in routes.Keys) Tile(cell, new Color32(36, 100, 191, 217), Blue);
                Tile(focus, new Color32(50, 138, 203, 255), Cream);
                foreach (var step in routes[focus])
                {
                    Vector2 dot = At(step) + new Vector2(56, 52);
                    Box(dot.x - 8, dot.y - 8, 16, 16, Cream);
                }
            }
            Tile(hero, new Color32(34, 72, 142, 255), Blue);
            Tile(enemy, new Color32(164, 66, 81, 255), Rose);
            if (aimed) Preview(focus);
            Sprite(knight, At(hero).x, At(hero).y - 6);
            Vector2 foe = Vector2.Lerp(At(enemy), At(Target), Mathf.Pow(impact / .32f, 2));
            Sprite(imp, foe.x, foe.y - 6 - 28 * Mathf.Sin(impact / .32f * Mathf.PI));
            Box(foe.x + 12, foe.y - 5, 88, 14, Ink);
            Box(foe.x + 16, foe.y - 1, 80 * hp / 12f, 6, Rose);

            Panel(new Rect(748, 64, 436, 588), Plum, Gold);
            Sprite(buckler, 766, 78);
            Text(1016, 134, "Shield Bash", 39, Cream);
            Box(786, 192, 360, 4, Line);
            Text(966, 237, $"Ember Imp     /     {hp} HP", 27, Cream);
            Box(790, 272, 352, 20, Ink);
            Box(794, 276, 344 * hp / 12f, 12, Rose);
            Text(966, 340, "-6 HP   /   BUMP +1", 31, aimed || done ? Gold : Soft);
            string hint = done ? "Hit!   /   Pushed one tile" : ready ? "Gold arrow marks landing" :
                moved ? "Undo to move closer" : $"Blue tiles   /   {routes[focus].Count} of {Steps} steps";
            Text(966, 389, hint, 22, done ? Mint : Blue);
            Button(Bash, done ? "Bash landed" : moved ? "Bash now" : "Move to marker", Gold, !moved || ready);
            Button(Undo, "Undo Move", Mint, moved);
            Text(966, 618, moved ? "Space   Bash      /      U   Undo" : "Or pick a blue tile beside the imp", 20, Soft);
        }
    }
}
