// Small Hours • MIT • Unity 6 URP
Shader "Small Hours/Cozy 2D/Pixel Water"
{
    Properties
    {
        [PerRendererData] _MainTex("Sprite", 2D) = "white" {}
        _Color("Tint", Color) = (1,1,1,1)
        [Toggle] _UseLights("Receive 2D Lights", Float) = 0
        _ReflectionTex("Upright bank image (optional)", 2D) = "black" {}
        _Reflection("Reflection strength", Range(0,1)) = 0
        [Toggle] _LiveBank("Mirror Camera Sorting Layer Texture", Float) = 0
        _Grid("Pixel grid (width, height)", Vector) = (240,88,0,0)
        _Shallow("Shallows", Color) = (0.21,0.73,0.73,1)
        _Deep("Depth", Color) = (0.055,0.28,0.42,1)
        _Foam("Foam", Color) = (0.94,1,0.88,1)
        _Speed("Speed", Range(0,5)) = 1
        _RipplePx("Ripple (pixels)", Range(0,10)) = 2
        _FoamPx("Foam width (pixels)", Range(0,8)) = 2
        _Sparkle("Sparkle", Range(0,1)) = 0.82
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
        TEXTURE2D(_ReflectionTex);
        SAMPLER(sampler_ReflectionTex);
        TEXTURE2D_X(_CameraSortingLayerTexture);
        CBUFFER_START(UnityPerMaterial)
            half4 _Color;
            float _UseLights;
            half4 _Shallow, _Deep, _Foam;
            float4 _Grid;
            float _LiveBank, _Reflection, _Speed, _RipplePx, _FoamPx, _Sparkle;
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
            float2 cells = max(_Grid.xy, 1.0);
            float2 p = floor(float2(i.uv.x, 1 - i.uv.y)*cells) + 0.5;
            float d = p.y / cells.y;
            float t = _Time.y * _Speed;
            float wave = sin(p.y*0.57 + t*2.7 + sin(0.095*p.x+t)) +
                         0.52*sin(1.29*p.y - 1.8*t + 0.15*p.x);
            float dx = round(_RipplePx * wave * (0.55+d));
            // The bottom of the upright bank image touches the upper shore.
            float2 hit = saturate(float2((p.x + dx)/cells.x, d));
            half3 reflected = SAMPLE_TEXTURE2D(_ReflectionTex, sampler_ReflectionTex, hit).rgb;
            // Screen UV derivatives preserve the render target's Y orientation.
            if (_LiveBank > 0.5)
            {
                float2 screen = GetNormalizedScreenSpaceUV(i.positionCS);
                float2 units = float2(ddx(screen.x), ddy(screen.y)) /
                    (float2(ddx(i.uv.x), ddy(i.uv.y)) + 1e-8);
                float2 mirror = screen + (float2(hit.x, 1+d) - i.uv) * units;
                reflected = SAMPLE_TEXTURE2D_X(_CameraSortingLayerTexture, sampler_PointClamp, saturate(mirror)).rgb;
            }
            half3 water = lerp(_Shallow.rgb, _Deep.rgb, smoothstep(0,1,d));
            water = lerp(water, reflected, _Reflection * (1 - 0.72*d));
            float edge = _FoamPx * (0.86 + 0.28*sin(p.x*0.17+t*2.4) + 0.18*sin(p.x*0.43-t));
            float glint = sin(p.x*0.23+t*2.1+p.y*3.4) + sin(p.y*1.83+p.x*0.043-t*2.0);
            float sheen = max(step(1.86,glint), 0.27*step(1.32,wave))*_Sparkle;
            float lip = (1-step(edge,p.y))*_Foam.a;
            half4 c = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv) * i.tint;
            c.rgb *= lerp(water, _Foam.rgb, max(lip, sheen));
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
