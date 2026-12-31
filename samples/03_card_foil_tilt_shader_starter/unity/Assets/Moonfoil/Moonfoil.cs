using UnityEngine;

namespace SmallHours.Moonfoil
{
    public sealed class Moonfoil : MonoBehaviour
    {
        public MeshRenderer card;
        Material surface;
        Vector2 target, tilt, velocity;
        bool foil = true;

        void Awake() => surface = card.material;
        void OnDestroy() => Destroy(surface);

        void Update()
        {
            target = Vector2.ClampMagnitude((View.Pointer - new Vector2(640,360)) / new Vector2(640,360), 1);
            if (View.Click)
            {
                foil = !foil;
                surface.SetFloat("_Foil", foil ? 1 : 0);
            }
        }

        // A damped spring in fixed steps avoids large impulses on slow frames.
        void FixedUpdate()
        {
            float dt = Time.fixedDeltaTime;
            velocity += ((target-tilt)*110 - velocity*14)*dt;
            tilt += velocity*dt;
            card.transform.rotation = Quaternion.Euler(-tilt.y*22,-tilt.x*30,-tilt.x*4.6f);
            surface.SetVector("_Tilt",tilt);
        }

        void OnGUI()
        {
            View.Begin();
            View.Badge(445,652,390,"Move to tilt    /    Click  ·  Foil " + (foil ? "ON" : "OFF"));
        }
    }
}
