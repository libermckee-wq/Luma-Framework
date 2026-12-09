#include "../Includes/Common.hlsl"

Texture2D<float4> sourceTexture : register(t0);

#ifndef HDR10_OUTPUT
#define HDR10_OUTPUT 1
#endif

// Converts DX11 scRGB linear BT.709 (1.0 = 80 nits) to DX12 FG-compatible formats
// (HDR10 PQ BT.2020 or sRGB SDR) since DLSS-G and XeSS-FG do not support FP16 swapchains.
float4 main(float4 pos : SV_Position) : SV_Target0
{
	float4 color = sourceTexture.Load(int3(pos.xy, 0));
	color = IsNaN_Strict(color) ? 0.0 : color;

#if HDR10_OUTPUT
	float3 bt2020 = max(BT709_To_BT2020(color.rgb), 0.0);
	color.rgb = saturate(Linear_to_PQ(bt2020 * (sRGB_WhiteLevelNits / HDR10_MaxWhiteNits), GCT_POSITIVE));
#else
	color.rgb = saturate(linear_to_sRGB_gamma(saturate(color.rgb), GCT_POSITIVE));
#endif
	color.a = saturate(color.a);

	return color;
}
