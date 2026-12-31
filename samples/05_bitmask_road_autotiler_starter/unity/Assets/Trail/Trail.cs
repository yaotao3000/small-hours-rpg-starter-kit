using UnityEngine;

namespace SmallHours.Trail
{
    public sealed class Trail : MonoBehaviour
    {
        const int Step = 80;
        public Texture2D garden, tiles;
        readonly bool[,] roads = new bool[16,9];
        bool painting, brush;
        Vector2Int hover;

        void Awake() => Restore();

        void Restore()
        {
            for (int x=0; x<16; ++x)
                for (int y=0; y<9; ++y)
                    roads[x,y] = x>=2 && x<=13 && y>=1 && y<=7 &&
                        ((y==1 && x>=4 && x<=7) || (x==4 && (y<=4 || y>=6)) ||
                         (x==7 && y<=6) || (y==4 && x<=10) || (x==10 && y>=3 && y<=6) ||
                         (x==12 && y<=3) || (y==3 && x>=10 && x<=12) || (y==6 && x>=4));
            painting = false;
        }

        // Missing neighbours, including those outside the board, contribute zero.
        public static int Mask(bool[,] map, int x, int y)
        {
            int bits = 0;
            if (y>0 && map[x,y-1]) bits |= 1;
            if (x+1<map.GetLength(0) && map[x+1,y]) bits |= 2;
            if (y+1<map.GetLength(1) && map[x,y+1]) bits |= 4;
            if (x>0 && map[x-1,y]) bits |= 8;
            return bits;
        }

        bool Inside => hover.x>=0 && hover.x<16 && hover.y>=0 && hover.y<9;

        void Update()
        {
            hover = Vector2Int.FloorToInt(View.Pointer/Step);
            if (View.Press("r")) Restore();
            if (!View.Held) painting = false;
            if (!Inside) return;
            if (View.Click)
            {
                brush = !roads[hover.x,hover.y];
                painting = true;
            }
            if (painting) roads[hover.x,hover.y] = brush;
        }

        void OnGUI()
        {
            View.Begin();
            GUI.DrawTexture(new Rect(0,0,1280,720),garden);
            for (int x=0; x<16; ++x)
                for (int y=0; y<9; ++y)
                {
                    Rect cell = new Rect(x*Step,y*Step,Step,Step);
                    if (roads[x,y])
                    {
                        int mask = Mask(roads,x,y);
                        Rect uv = new Rect((mask%4)*0.25f,(3-(mask>>2))*0.25f,0.25f,0.25f);
                        GUI.DrawTextureWithTexCoords(cell,tiles,uv);
                    }
                    if (x==hover.x && y==hover.y)
                        GUI.DrawTexture(cell,Texture2D.whiteTexture,ScaleMode.StretchToFill,true,0,
                            new Color32(255,243,197,255),4,0);
                }
            int value = Inside ? Mask(roads,hover.x,hover.y) : Mask(roads,7,4);
            View.Badge(34,28,235,$"NESW   /   Mask {value:00}");
            View.Badge(370,652,540,"Drag  Paint or erase     /     R  Reset");
        }
    }
}
