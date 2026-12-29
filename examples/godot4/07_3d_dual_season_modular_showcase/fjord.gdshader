shader_type sky;
// A continuous panorama for the orbit camera. Each ridge is sampled on a
// direction circle so there is no seam when the camera passes north.
uniform bool winter = false;
uniform vec3 sun_direction = vec3(-0.72, 0.13, -0.68);

float ridge(vec2 d, float n) {
	return 0.5 + 0.20*sin(d.x*17.0+n) + 0.17*cos(d.y*32.0-n)
		+ 0.08*sin((d.x+d.y)*69.0+n) + 0.04*cos(d.x*151.0)
		+ 0.015*cos(d.y*377.0+n);
}

void sky() {
	vec3 ray = EYEDIR;
	vec2 d = normalize(ray.xz + vec2(0.0001));
	float glow = max(dot(ray,normalize(sun_direction)),0.0);
	vec3 light = winter ? vec3(0.56,0.91,1.0) : vec3(1.0,0.53,0.19);
	vec3 horizon = winter ? vec3(0.41,0.67,0.94) : vec3(1.1,0.76,0.44);
	vec3 zenith = winter ? vec3(0.018,0.047,0.15) : vec3(0.045,0.28,0.41);
	vec3 sky = mix(horizon,zenith,smoothstep(0.0,0.58,ray.y));
	sky += light*(0.95*pow(glow,10.0)+2.1*pow(glow,220.0)+3.0*smoothstep(0.99945,0.99955,glow));
	float peak = 0.19*ridge(d,0.6)+0.01;
	float snow = smoothstep(0.115,0.175,ray.y+0.05*sin(d.x*60.0+ray.y*25.0));
	if (ray.y < peak) {
		sky = mix(zenith*0.68,horizon,0.22+snow*0.54+0.21*pow(glow,12.0));
	}
	if (ray.y < ridge(d,4.5)*0.092) {
		sky = mix(zenith*0.31,horizon,0.085+0.18*pow(glow,12.0));
	}
	COLOR = mix(sky,horizon*0.66,0.6*exp(-abs(ray.y)*68.0));
}
