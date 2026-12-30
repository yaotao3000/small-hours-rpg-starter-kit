// Small Hours • MIT. Draw a horizontal, unrotated water rectangle after the far bank.
shader_type canvas_item;

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 shallow : source_color = vec4(0.21, 0.73, 0.73, 1.0);
uniform vec4 deep : source_color = vec4(0.055, 0.28, 0.42, 1.0);
uniform vec4 foam : source_color = vec4(0.94, 1.0, 0.88, 1.0);
uniform vec2 grid = vec2(240.0, 88.0);
uniform float speed : hint_range(0.0, 5.0, 0.05) = 1.0;
uniform float ripple_px : hint_range(0.0, 10.0, 0.25) = 2.0;
uniform float reflection : hint_range(0.0, 1.0) = 0.65;
uniform float foam_px : hint_range(0.0, 8.0, 0.1) = 2.0;
uniform float sparkle : hint_range(0.0, 1.0) = 0.82;

void fragment() {
    vec2 cells = max(grid, vec2(1.0));
    vec2 p = floor(UV * cells) + 0.5;
    float d = p.y / cells.y;
    float t = TIME * speed;
    float wave = sin(p.y*0.57 + t*2.7 + sin(0.095*p.x + t)) +
        0.52*sin(1.29*p.y - 1.8*t + 0.15*p.x);
    float dx = round(ripple_px * wave * (0.55 + d));
    // dFdy converts local depth to screen pixels, including Camera2D zoom.
    vec2 span = SCREEN_PIXEL_SIZE / max(fwidth(UV), vec2(0.00001));
    vec2 hit = SCREEN_UV + (p / cells - UV) * span;
    hit += vec2(dx / cells.x, -2.0*d) * span;
    vec3 reflected = textureLod(scene, clamp(hit, vec2(0.0), vec2(1.0)), 0.0).rgb;
    vec3 water = mix(shallow.rgb, deep.rgb, smoothstep(0.0, 1.0, d));
    water = mix(water, reflected, reflection * (1.0 - 0.72*d) * step(0.0, hit.y));
    float edge = foam_px * (0.86 + 0.28*sin(p.x*0.17+t*2.4) + 0.18*sin(p.x*0.43-t));
    float glint = sin(p.x*0.23+t*2.1 + p.y*3.4) + sin(p.y*1.83 + p.x*0.043 - t*2.0);
    float flecks = step(1.86, glint) * sparkle;
    float crest = step(1.32, wave) * 0.27 * sparkle;
    float lip = (1.0-step(edge, p.y)) * foam.a;
    COLOR.rgb *= mix(water, foam.rgb, max(lip, max(flecks, crest)));
}
