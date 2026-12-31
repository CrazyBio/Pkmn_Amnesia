shader_type canvas_item;
render_mode blend_premul_alpha;
// The dark over Kindle Hollow, with one hole for the campfire and a small one around the player. All torches together
// are one small picture of the land, so a hundred cost no more than one.

uniform float strength = 0.9;
uniform float brightness = 1.0; // of everything but the flames themselves
uniform vec3 fire; // x, y, radius, in base pixels
uniform vec3 player;
uniform sampler2D torches : filter_linear, repeat_disable; // red: light on the ground, green: the flames
uniform vec2 origin; // where the corner of the land is on the screen
uniform vec2 land = vec2(1800.0, 1100.0); // its size there
uniform float flicker = 1.0;
uniform vec4 sky; // the glow of dawn and dusk
uniform float night = 1.0; // by day a torch hardly shows
const vec2 SCREEN = vec2(640.0, 360.0);

float hole(vec3 h, float amount, vec2 p) {
	float d = distance(p, h.xy) / h.z;
	return amount * (d < 0.5 ? mix(1.0, 0.72, d * 2.0) : mix(0.72, 0.0, min(d * 2.0 - 1.0, 1.0)));
}

void fragment() {
	vec2 p = UV * SCREEN;
	vec2 torch = texture(torches, (p - origin) / land).rg;
	float light = torch.r * flicker * mix(0.25, 1.0, night);
	float a = strength * (1.0 - hole(fire, 1.0, p)) * (1.0 - hole(player, 0.75, p)) * (1.0 - light);
	float flames = 1.0 - smoothstep(0.06, 0.16, distance(p, fire.xy - vec2(0.0, 14.0)) / fire.z);
	float keep = mix(brightness, 1.0, max(max(flames, torch.g) * 0.8, light * 0.75));
	float cover = 1.0 - (1.0 - a) * keep; // darkens the picture and the night colour alike
	COLOR = vec4(vec3(4.0, 12.0, 16.0) / 255.0 * keep * a + vec3(1.0, 0.47, 0.18) * light * 0.15 + sky.rgb, cover);
}