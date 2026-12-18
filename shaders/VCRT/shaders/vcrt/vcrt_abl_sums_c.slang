#version 450
// pkg182 (2026-12-05): STAGE C of the beam-current sums (see vcrt_abl_sums_b.slang): adds the 8 x 6 block sums into ONE texel, RG32F: R = sum of the 2304 ABL grid points, G = sum of the 576 HV grid points
// (the raw sums; the chroma pass divides by 2304 / 576 and by the chassis reference exactly as before).
#pragma format R32G32_SFLOAT
layout(push_constant) uniform Push { vec4 SourceSize; vec4 OriginalSize; vec4 OutputSize; uint FrameCount; } params;
layout(std140, set = 0, binding = 0) uniform UBO { mat4 MVP; } global;
#pragma stage vertex
layout(location = 0) in vec4 Position;
layout(location = 1) in vec2 TexCoord;
layout(location = 0) out vec2 vTexCoord;
void main() { gl_Position = global.MVP * Position; vTexCoord = TexCoord; }
#pragma stage fragment
layout(location = 0) in vec2 vTexCoord;
layout(location = 0) out vec4 FragColor;
layout(set = 0, binding = 2) uniform sampler2D Source;
void main()
{
	vec2 s = vec2(0.0);
	for (int j = 0; j < 6; ++j)
		for (int i = 0; i < 8; ++i) s += texelFetch(Source, ivec2(i, j), 0).rg;
	FragColor = vec4(s, 0.0, 0.0);
}
