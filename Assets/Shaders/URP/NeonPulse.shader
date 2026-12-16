Shader "Subway Nexus/Neon Pulse"
{
    Properties
    {
        _BaseColor ("Base Color", Color) = (0.02, 0.18, 0.24, 1)
        _EmissionColor ("Emission Color", Color) = (0.02, 0.8, 1, 1)
        _RimColor ("Rim Color", Color) = (0.02, 0.55, 0.9, 1)
        _PulseSpeed ("Pulse Speed", Range(0, 8)) = 2
        _PulseMin ("Pulse Minimum", Range(0, 1)) = 0.35
        _PulseMax ("Pulse Maximum", Range(0, 4)) = 1.4
        _FresnelPower ("Fresnel Power", Range(0.5, 8)) = 3
    }

    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Opaque"
            "Queue" = "Geometry"
        }

        Pass
        {
            Name "NeonForward"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                float4 _EmissionColor;
                float4 _RimColor;
                float _PulseSpeed;
                float _PulseMin;
                float _PulseMax;
                float _FresnelPower;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float3 normalWS : TEXCOORD0;
                float3 viewDirWS : TEXCOORD1;
            };

            Varyings Vert(Attributes input)
            {
                Varyings output;
                VertexPositionInputs positions = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionHCS = positions.positionCS;
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);
                output.viewDirWS = GetWorldSpaceViewDir(positions.positionWS);
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                float3 normalWS = normalize(input.normalWS);
                float3 viewDirWS = normalize(input.viewDirWS);
                float fresnel = pow(1.0 - saturate(dot(normalWS, viewDirWS)), max(0.5, _FresnelPower));
                float pulse = lerp(_PulseMin, _PulseMax, 0.5 + 0.5 * sin(_Time.y * _PulseSpeed));
                float3 color = _BaseColor.rgb + _EmissionColor.rgb * pulse + _RimColor.rgb * fresnel;
                return half4(color, 1.0);
            }
            ENDHLSL
        }
    }
    FallBack Off
}