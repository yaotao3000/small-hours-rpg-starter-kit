shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D face : source_color, filter_nearest;
uniform vec2 tilt;
uniform bool foil = true;

void fragment() {
	vec3 paper = texture(face, UV).rgb;
	float phase = UV.x * 0.87 + UV.y * 0.49 + dot(tilt, vec2(0.4, 0.3)) + 0.09*sin(TIME);
	float band = pow(max(0., cos(6.28318 * phase)), 3.);
	vec3 rainbow = 0.5 + 0.5*cos(6.28318*(phase*2.4 + vec3(0., 0.67, 0.33)));
	float etching = 0.8 + 0.2*cos(405.*(UV.x - UV.y));
	vec3 shine = (0.12 + 0.62 * band) * rainbow * etching;
	ALBEDO = foil ? paper + (1.-paper)*shine : paper;
}
