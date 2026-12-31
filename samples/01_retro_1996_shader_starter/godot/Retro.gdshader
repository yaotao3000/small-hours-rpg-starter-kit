shader_type spatial;
render_mode unshaded;

uniform vec4 paint : source_color = vec4(1.0);
uniform bool snap = true;
uniform bool dither = true;
uniform float rows : hint_range(60, 480) = 144.;
varying float light;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (snap) {
		vec2 grid = 0.5 * rows * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
		clip.xy = round(clip.xy / clip.w * grid) / grid * clip.w;
	}
	POSITION = clip;
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	light = 0.68 + 0.38 * dot(n, normalize(vec3(-0.8, 0.9, 0.45)));
}

void fragment() {
	const int bayer[16] = int[16](0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5);
	vec3 c = paint.rgb * light + vec3(0.04, 0.02, 0.13) * (1.0 - light);
	if (dither) {
		ivec2 cell = ivec2(FRAGCOORD.xy * rows / VIEWPORT_SIZE.y) % 4;
		float threshold = (float(bayer[cell.y * 4 + cell.x]) + 0.5) / 16.;
		c = floor(c * 9. + threshold) / 9.;
	}
	ALBEDO = c;
}
