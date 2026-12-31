using UnityEngine;

namespace SmallHours.Seasons
{
    public sealed class Seasons : MonoBehaviour
    {
        public Texture2D valley, lights;
        public float hour = 15;
        bool rain, paused;
        static readonly float[] Hours = { 0,5,7,11,16,19,21,24 };
        static readonly Color[] Tints = {
            new Color32(67,70,139,255), new Color32(103,99,161,255),
            new Color32(255,175,161,255), new Color32(255,254,254,255),
            new Color32(255,254,220,255), new Color32(255,153,124,255),
            new Color32(106,90,157,255), new Color32(67,70,139,255)
        };

        public static Color LightAt(float h)
        {
            for (int i=1; i<Hours.Length; i++)
            {
                if (h > Hours[i]) continue;
                float t = Mathf.InverseLerp(Hours[i-1],Hours[i],h);
                return Color.Lerp(Tints[i-1],Tints[i],Mathf.SmoothStep(0,1,t));
            }
            return Tints[0];
        }

        void Update()
        {
            if (View.Press("space")) paused = !paused;
            if (View.Press("leftArrow")) hour--;
            if (View.Press("rightArrow")) hour++;
            if (View.Click) rain = !rain;
            hour = Mathf.Repeat(hour + (paused ? 0 : Time.deltaTime*0.5f),24);
        }

        void OnGUI()
        {
            View.Begin();
            Rect canvas = new Rect(0,0,1280,720);
            Color light = LightAt(hour);
            GUI.color = light;
            GUI.DrawTexture(canvas,valley);
            GUI.color = new Color(1,1,1,1-Mathf.SmoothStep(0,1,Mathf.InverseLerp(0.34f,0.79f,light.g)));
            GUI.DrawTexture(canvas,lights);
            float time = Time.time;
            GUI.BeginGroup(canvas);
            for (int i=0; i<(rain ? 98 : 48); i++)
            {
                float y = Mathf.Repeat(i*171+time*(rain ? 540+i%7*21 : 41+i%7*5),740)-10;
                float x = Mathf.Repeat(i*341-y*0.28f+(rain ? 0 : Mathf.Sin(time*1.7f+i)*49),1280);
                if (rain)
                {
                    GUI.color = new Color32(199,237,255,186);
                    for (int j=0; j<6; ++j)
                        GUI.DrawTexture(new Rect(x-j,y+j*4,2,4),Texture2D.whiteTexture);
                }
                else
                {
                    GUI.color = new Color32(255,165,186,255);
                    GUI.DrawTexture(new Rect(x,y,10,6),Texture2D.whiteTexture);
                    GUI.color = new Color32(255,223,212,255);
                    GUI.DrawTexture(new Rect(x+4,y-3,8,6),Texture2D.whiteTexture);
                }
            }
            GUI.EndGroup();
            View.Badge(32,32,236,$"{(int)hour:00}:{(int)(hour*60)%60:00}     /     {(rain ? "Rain" : "Petals")}{(paused ? "  II" : "")}");
            View.Badge(317,648,646,"Click  Weather    /    Space  Pause    /    Left + Right  Hour");
        }
    }
}
