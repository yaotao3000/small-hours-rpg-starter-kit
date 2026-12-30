// Small Hours • MIT • Unity 6 URP
Shader "Small Hours/Cozy 2D/Wind Foliage"
{
    Properties
    {
        [PerRendererData] _MainTex("Sprite", 2D) = "white" {}
        _Color("Tint", Color) = (1,1,1,1)
        [Toggle] _UseLights("Receive 2D Lights", Float) = 0
        _SwayPx("Sway (texels)", Range(0,16)) = 3
        _Speed("Speed", Range(0,6)) = 1
        _RootLock("Pinned fraction", Range(0,0.9)) = 0.14
        _Phase("Phase", Range(-6.283,6.283)) = 0
        [Toggle] _Snap("Snap to texels", Float) = 1
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent" "RenderType"="Transparent" "CanUseSpriteAtlas"="False" }
        ZWrite Off
        Cull Off
        Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/Shaders/2D/Include/Core2D.hlsl"
        TEXTURE2D(_MainTex);
        SAMPLER(sampler_MainTex);
        float4 _MainTex_TexelSize;
        CBUFFER_START(UnityPerMaterial)
            half4 _Color;
            float _UseLights;
            float _SwayPx, _Speed, _RootLock, _Phase, _Snap;
        CBUFFER_END

        struct Attributes
        {
            COMMON_2D_INPUTS
            half4 color : COLOR;
        };
        struct Varyings
        {
            COMMON_2D_LIT_OUTPUTS
            half4 tint : COLOR;
        };

        Varyings Vert(Attributes v)
        {
            Varyings o = (Varyings)0;
            UNITY_SETUP_INSTANCE_ID(v);
            UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
            SetUpSpriteInstanceProperties();
            o.positionCS = TransformObjectToHClip(UnityFlipSprite(v.positionOS, unity_SpriteProps.xy));
            o.lightingUV = ComputeScreenPos(o.positionCS / o.positionCS.w).xy;
            o.uv = v.uv;
            o.tint = v.color * _Color * unity_SpriteColor;
            return o;
        }

        half4 Paint(Varyings i) : SV_Target
        {
            float h = saturate((i.uv.y - _RootLock) / (1 - _RootLock));
            float phase = _Phase + dot(TransformObjectToWorld(float3(0,0,0)).xy, float2(1.3,0.55));
            float t = _Time.y * _Speed;
            float gust = 0.72*sin(2.8*t + phase) + 0.28*sin(5.3*t + phase + 2*h);
            float dx = _SwayPx * gust * h * (0.55 + 0.45*h);
            float2 uv = i.uv;
            uv.x -= (_Snap > 0.5 ? round(dx) : dx) * _MainTex_TexelSize.x;
            half4 c = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv) * i.tint;
            c.a *= step(0, uv.x) * step(uv.x, 1);
            return c;
        }
        ENDHLSL

        Pass
        {
            Name "Sprite2D"
            Tags { "LightMode"="Universal2D" }
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment SpriteFrag
            #pragma multi_compile_instancing
            #pragma multi_compile _ USE_SHAPE_LIGHT_TYPE_0
            #pragma multi_compile _ USE_SHAPE_LIGHT_TYPE_1
            #pragma multi_compile _ USE_SHAPE_LIGHT_TYPE_2
            #pragma multi_compile _ USE_SHAPE_LIGHT_TYPE_3
            #include "Packages/com.unity.render-pipelines.universal/Shaders/2D/Include/CombinedShapeLightShared.hlsl"
            half4 SpriteFrag(Varyings i) : SV_Target
            {
                half4 c = Paint(i);
                if (_UseLights < 0.5) return c;
                SurfaceData2D surface;
                InputData2D input;
                InitializeSurfaceData(c.rgb, c.a, half4(1,1,1,1), half3(0,0,1), surface);
                InitializeInputData(i.uv, i.lightingUV, input);
                return CombinedShapeLightShared(surface, input);
            }
            ENDHLSL
        }
        Pass
        {
            Name "Forward"
            Tags { "LightMode"="UniversalForward" }
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Paint
            #pragma multi_compile_instancing
            ENDHLSL
        }
    }
}
