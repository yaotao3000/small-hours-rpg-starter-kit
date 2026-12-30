// Small Hours • MIT. Use the whole texture, with transparent side gutters.
shader_type canvas_item;

uniform float sway_px : hint_range(0.0, 16.0, 0.25) = 3.0;
uniform float speed : hint_range(0.0, 6.0, 0.05) = 1.0;
uniform float root_lock : hint_range(0.0, 0.9, 0.01) = 0.14;
uniform float phase : hint_range(-6.283, 6.283) = 0.0;
uniform bool snap_to_texels = true;
varying vec4 tint;
varying float wind_phase;

void vertex() {
    tint = COLOR;
    // Adjacent plants share a gust without needing unique materials.
    wind_phase = phase + dot(MODEL_MATRIX[3].xy, vec2(0.029, 0.011));
}

void fragment() {
    float h = clamp((1.0 - UV.y - root_lock) / (1.0 - root_lock), 0.0, 1.0);
    float t = TIME * speed;
    float gust = 0.72 * sin(2.8*t + wind_phase) + 0.28 * sin(5.3*t + wind_phase + 2.0*h);
    float dx = sway_px * gust * h * (0.55 + 0.45*h);
    vec2 uv = UV - vec2((snap_to_texels ? round(dx) : dx) * TEXTURE_PIXEL_SIZE.x, 0.0);
    COLOR = texture(TEXTURE, uv) * tint * step(0.0, uv.x) * step(uv.x, 1.0);
}
