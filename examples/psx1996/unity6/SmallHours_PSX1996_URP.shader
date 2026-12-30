// SPDX-License-Identifier: MIT
Shader "Small Hours/PSX 1996 URP"
{
    Properties
    {
        [MainTexture] _BaseMap ("Albedo", 2D) = "white" {}
        [MainColor] _BaseColor ("Tint", Color) = (1,1,1,1)
        [ToggleUI] _VertexSnap ("Vertex snap", Float) = 1
        [ToggleUI] _AffineUV ("Affine UVs", Float) = 1
        [ToggleUI] _Dither ("Bayer dither", Float) = 1
        _GridHeight ("Snap grid height", Range(48,480)) = 180
        [IntRange] _Steps ("RGB steps per channel", Range(3,31)) = 15
        [IntRange] _Cell ("Dither cell (pixels)", Range(1,6)) = 1
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" }
        Pass
        {
            Name "Retro"
            Tags { "LightMode"="UniversalForwardOnly" }
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);
            CBUFFER_START(UnityPerMaterial)
                float4 _BaseMap_ST;
                float4 _BaseColor;
                float _VertexSnap, _AffineUV, _Dither, _GridHeight, _Steps, _Cell;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
            };
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 weightedUV : TEXCOORD0;
                half3 normalWS : TEXCOORD1;
            };

            Varyings Vert(Attributes v)
            {
                Varyings o;
                float4 p = TransformObjectToHClip(v.positionOS.xyz);
                if (_VertexSnap > 0.5 && p.w > 0.0001)
                {
                    float2 grid = max(1.0, round(_GridHeight * _ScaledScreenParams.xy / _ScaledScreenParams.y));
                    float2 screen = (p.xy / p.w * 0.5 + 0.5) * grid;
                    p.xy = (floor(screen + 0.5) / grid * 2.0 - 1.0) * p.w;
                }
                o.positionCS = p;
                // Cancel perspective correction by interpolating (uv*w, w) together.
                o.weightedUV = float3(TRANSFORM_TEX(v.uv, _BaseMap), 1.0) * (_AffineUV > 0.5 ? p.w : 1.0);
                o.normalWS = TransformObjectToWorldNormal(v.normalOS);
                return o;
            }

            half4 Frag(Varyings i) : SV_Target
            {
                float2 uv = i.weightedUV.xy / max(i.weightedUV.z, 0.00001);
                float3 rgb = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv).rgb * _BaseColor.rgb;
                if (_Dither > 0.5)
                {
                    static const int bayer[16] = { 0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5 };
                    uint2 cell = (uint2)floor(i.positionCS.xy / max(1.0, _Cell)) % 4u;
                    float threshold = (bayer[cell.y * 4u + cell.x] + 0.5) / 16.0;
                    float steps = max(1.0, round(_Steps));
                    #if !defined(UNITY_COLORSPACE_GAMMA)
                        rgb = LinearToSRGB(rgb);
                    #endif
                    rgb = floor(saturate(rgb) * steps + threshold) / steps;
                    #if !defined(UNITY_COLORSPACE_GAMMA)
                        rgb = SRGBToLinear(rgb);
                    #endif
                }
                Light sun = GetMainLight();
                half3 n = normalize(i.normalWS);
                half3 lit = max(SampleSH(n), 0.14h) + saturate(dot(n, sun.direction)) * sun.color * sun.distanceAttenuation;
                return half4(rgb * lit, 1.0h);
            }
            ENDHLSL
        }
    }
}
