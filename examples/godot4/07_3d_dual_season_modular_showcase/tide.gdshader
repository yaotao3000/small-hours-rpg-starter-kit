shader_type spatial;
uniform sampler2D ripples : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 deep : source_color = vec3(0.04,0.20,0.23);
uniform vec3 shallow : source_color = vec3(0.07,0.39,0.42);
varying vec2 metres;

void vertex() {
	metres = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
}

void fragment() {
	// Scale by world metres so the texture survives changes to the plane size.
	vec2 uv = metres * vec2(0.12,0.28);
	vec2 a = texture(ripples, uv+vec2(TIME*0.012,0.0)).rg;
	vec2 b = texture(ripples, uv*1.7-vec2(0.0,TIME*0.016)).rg;
	NORMAL_MAP = vec3(0.5+(a+b-1.0)*0.45,1.0);
	ALBEDO = mix(shallow, deep, smoothstep(1.5,13.0,length(metres)));
	ROUGHNESS = 0.22;
	METALLIC = 0.22;
}
