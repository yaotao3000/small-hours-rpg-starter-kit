Shader "Small Hours/Moonfoil"
{
    Properties
    {
        _Face ("Card face", 2D) = "white" {}
        _Tilt ("Tilt XY", Vector) = (0,0,0,0)
        [ToggleUI] _Foil ("Foil", Float) = 1
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" }
        Pass
        {
            Cull Off
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            TEXTURE2D(_Face);
            SAMPLER(sampler_Face);
            CBUFFER_START(UnityPerMaterial)
                float4 _Tilt;
                float _Foil;
            CBUFFER_END
            struct Varyings { float4 vertex:SV_POSITION; float2 uv:TEXCOORD0; };
            Varyings Vert(float3 position:POSITION, float2 uv:TEXCOORD0)
            {
                Varyings o;
                o.vertex = TransformObjectToHClip(position);
                o.uv = uv;
                return o;
            }
            half4 Frag(Varyings i):SV_Target
            {
                float3 paper = SAMPLE_TEXTURE2D(_Face,sampler_Face,i.uv).rgb;
                float2 uv = float2(i.uv.x,1-i.uv.y);
                float phase = dot(uv,float2(0.87,0.49)) + dot(_Tilt.xy,float2(0.4,0.3)) + 0.09*sin(_Time.y);
                float band = pow(max(0.0, cos(6.28318*phase)),3.0);
                float3 rainbow = 0.5 + 0.5*cos(6.28318*(phase*2.4+float3(0,0.67,0.33)));
                float etching = 0.8 + 0.2*cos(405*(uv.x-uv.y));
                float3 shine = (0.12 + 0.62*band) * rainbow * etching;
                return half4(_Foil > 0.5 ? paper + (1-paper)*shine : paper,1);
            }
            ENDHLSL
        }
    }
}
