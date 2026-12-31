Shader "Small Hours/Beacon"
{
    Properties
    {
        _Paint ("Paint", Color) = (1,1,1,1)
        _Rows ("Virtual height", Range(60,480)) = 144
        [ToggleUI] _Snap ("Vertex snap", Float) = 1
        [ToggleUI] _Dither ("Bayer dither", Float) = 1
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" }
        Pass
        {
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma target 3.5
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            CBUFFER_START(UnityPerMaterial)
                float4 _Paint;
                float _Rows, _Snap, _Dither;
            CBUFFER_END
            struct Varyings { float4 vertex:SV_POSITION; float shade:TEXCOORD0; };
            Varyings Vert(float3 position:POSITION, float3 normal:NORMAL)
            {
                Varyings o;
                float4 clipPos = TransformObjectToHClip(position);
                float2 grid = 0.5 * _Rows * _ScreenParams.xy / _ScreenParams.y;
                if (_Snap > 0.5)
                    clipPos.xy = round(clipPos.xy / clipPos.w * grid) / grid * clipPos.w;
                o.vertex = clipPos;
                o.shade = 0.68 + 0.38 * dot(TransformObjectToWorldNormal(normal), normalize(float3(-0.8,0.9,-0.45)));
                return o;
            }
            half4 Frag(Varyings i):SV_Target
            {
                static const int bayer[16] = {0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5};
                float3 c = _Paint.rgb*i.shade + float3(0.04,0.02,0.13)*(1-i.shade);
                if (_Dither > 0.5)
                {
                    uint2 cell = uint2(i.vertex.xy * _Rows / _ScreenParams.y) & 3u;
                    float threshold = (bayer[cell.y*4+cell.x] + 0.5) / 16;
                    c = floor(c*9 + threshold) / 9;
                }
                return half4(c,1);
            }
            ENDHLSL
        }
    }
}
