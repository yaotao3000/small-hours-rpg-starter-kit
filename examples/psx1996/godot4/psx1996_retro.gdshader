// SPDX-License-Identifier: MIT
shader_type spatial;

uniform sampler2D base_map : source_color, hint_default_white, filter_nearest_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool vertex_snap = true;
uniform bool affine_uv = true;
uniform bool dither = true;
uniform float grid_height : hint_range(48.0, 480.0, 1.0) = 180.0;
uniform float rgb_steps : hint_range(3.0, 31.0, 1.0) = 15.0;
uniform float cell_size : hint_range(1.0, 6.0, 1.0) = 1.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.75;
uniform float glow : hint_range(0.0, 2.0) = 0.0;

varying vec3 weighted_uv;
const int BAYER[16] = {0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5};

void vertex() {
    vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
    if (vertex_snap && p.w > 0.0001) {
        vec2 grid = max(round(grid_height * VIEWPORT_SIZE / VIEWPORT_SIZE.y), vec2(1.0));
        vec2 screen = (p.xy / p.w * 0.5 + 0.5) * grid;
        p.xy = (floor(screen + 0.5) / grid * 2.0 - 1.0) * p.w;
    }
    POSITION = p;
    // The rasterizer divides both varyings by w. Their ratio recovers affine UVs.
    weighted_uv = vec3(UV, 1.0) * (affine_uv ? p.w : 1.0);
}

void fragment() {
    vec2 uv = weighted_uv.xy / max(weighted_uv.z, 0.00001);
    vec3 rgb = texture(base_map, uv).rgb * tint.rgb;
    if (dither) {
        ivec2 cell = ivec2(floor(FRAGCOORD.xy / max(1.0, cell_size))) % 4;
        float threshold = (float(BAYER[cell.y * 4 + cell.x]) + 0.5) / 16.0;
        float steps = max(1.0, round(rgb_steps));
        // Quantize the base color before Godot applies scene lighting.
        if (!OUTPUT_IS_SRGB) {
            rgb = mix(12.92 * rgb, 1.055 * pow(rgb, vec3(1.0 / 2.4)) - 0.055,
                      greaterThan(rgb, vec3(0.0031308)));
        }
        rgb = floor(clamp(rgb, 0.0, 1.0) * steps + threshold) / steps;
        if (!OUTPUT_IS_SRGB) {
            rgb = mix(rgb / 12.92, pow((rgb + 0.055) / 1.055, vec3(2.4)),
                      greaterThan(rgb, vec3(0.04045)));
        }
    }
    ALBEDO = rgb;
    ROUGHNESS = roughness;
    EMISSION = rgb * glow;
}
