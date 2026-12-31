using System.Collections.Generic;
using UnityEngine;

namespace SmallHours.Beacon
{
    public sealed class Beacon : MonoBehaviour
    {
        public Shader retro;
        readonly Dictionary<string,Material> paints = new();
        bool snap = true, dither = true;

        void Awake()
        {
            Part(0,-2.65f,0,3.05f,2.68f,0.52f,"40345e",12);
            Part(0,-2.24f,0,2.81f,3.07f,0.42f,"e38668",12);
            Part(0,-1.96f,0,2.76f,2.83f,0.18f,"86bb73",12);
            for (int i=0; i<5; ++i)
                Part(0,-1.54f+i*0.65f,0,0.9f-i*0.08f,0.98f-i*0.08f,0.66f,i%2==0 ? "ffdfac" : "ed494a");
            Part(0,1.43f,0,0.98f,0.74f,0.22f,"392d53");
            Part(0,1.96f,0,0.55f,0.55f,0.9f,"ffca47");
            for (int i=0; i<8; ++i)
            {
                float a = i*Mathf.PI/4;
                Part(Mathf.Sin(a)*0.54f,1.96f,Mathf.Cos(a)*0.54f,0.047f,0.047f,0.92f,"4e3154");
                Part(Mathf.Sin(a)*0.9f,1.72f,Mathf.Cos(a)*0.9f,0.028f,0.028f,0.45f,"392d53");
            }
            Part(0,2.67f,0,0.05f,0.86f,0.62f,"db3746");
            Part(0,3.08f,0,0.03f,0.08f,0.4f,"432f50");
            Part(0,-1.35f,0.87f,0.25f,0.29f,1.06f,"4e3154");
            for (int i=0; i<4; ++i)
                Part(0,-1.84f,1.34f+i*0.36f,0.22f,0.25f,0.08f,"f9bb82",6);
            Tree(-1.72f,1.2f,0.33f);
            Tree(1.65f,0.85f,0.85f);
            Tree(1.75f,1.1f,-0.68f);
            Tree(-0.72f,0.85f,-1.6f);
        }

        void Tree(float x, float scale, float z)
        {
            Part(x,-1.6f,z,0.12f,0.12f,0.65f,"663952");
            string[] pine = { "195063", "267872", "54ab78" };
            for (int j=0; j<3; ++j)
                Part(x,-1.57f+(0.48f+j*0.46f)*scale,z,0,(0.72f-j*0.11f)*scale,1.32f*scale,pine[j],7);
        }

        // Each frustum has separate cap vertices so its rim keeps a hard edge.
        void Part(float x,float y,float z,float top,float bottom,float height,string tint,int n=8)
        {
            if (!paints.TryGetValue(tint,out Material paint))
            {
                ColorUtility.TryParseHtmlString("#"+tint,out Color color);
                paints[tint] = paint = new Material(retro);
                paint.SetColor("_Paint",color);
            }
            var v = new Vector3[n*4+2];
            var t = new List<int>();
            v[4*n] = Vector3.up*height/2;
            v[4*n+1] = -v[4*n];
            for (int i=0; i<n; ++i)
            {
                float a = i*2*Mathf.PI/n;
                var radial = new Vector3(Mathf.Sin(a),0,Mathf.Cos(a));
                int j = (i+1)%n;
                v[i] = v[i+2*n] = radial*top + v[n*4];
                v[i+n] = v[i+3*n] = radial*bottom + v[n*4+1];
                t.AddRange(new[] {i,i+n,j+n, i,j+n,j, 4*n,i+2*n,j+2*n, 4*n+1,j+3*n,i+3*n});
            }
            var mesh = new Mesh { vertices=v, triangles=t.ToArray() };
            mesh.RecalculateNormals();
            var part = new GameObject("Frustum",typeof(MeshFilter),typeof(MeshRenderer));
            part.transform.SetParent(transform,false);
            part.transform.localPosition = new Vector3(x,y,-z);
            part.GetComponent<MeshFilter>().sharedMesh = mesh;
            part.GetComponent<MeshRenderer>().sharedMaterial = paint;
        }

        void Update()
        {
            transform.Rotate(0,-18*Time.deltaTime,0);
            bool v = View.Press("v"), d = View.Press("d");
            if (!v && !d) return;
            if (v) snap = !snap;
            if (d) dither = !dither;
            foreach (Material paint in paints.Values)
            {
                paint.SetFloat("_Snap",snap ? 1 : 0);
                paint.SetFloat("_Dither",dither ? 1 : 0);
            }
        }

        void OnGUI()
        {
            View.Begin();
            View.Badge(433,646,414,$"[V]  Snap  {(snap ? "ON" : "OFF")}       [D]  Dither  {(dither ? "ON" : "OFF")}");
        }

        void OnDestroy()
        {
            foreach (var paint in paints.Values) Destroy(paint);
            foreach (var part in GetComponentsInChildren<MeshFilter>()) Destroy(part.sharedMesh);
        }
    }
}
