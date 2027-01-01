shader_type canvas_item;
// A waterfall. falls.gd says for each point what it belongs to: COLOR.r is the part, COLOR.b half the width there
// in hundreds of units.

uniform float clock; // the one of water.gdshader: every speed here has two decimals, so that it goes round with it
varying vec2 at;
varying vec4 part;

float hash(vec2 p) {
	p = mod(p, 289.0); // small numbers, or a phone runs out of digits after a while
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	at = VERTEX;
	part = COLOR;
}

void fragment() {
	vec3 deep = vec3(0.13, 0.36, 0.41);
	vec3 middle = vec3(0.30, 0.58, 0.62);
	vec3 light = vec3(0.66, 0.87, 0.87);
	vec3 white = vec3(0.94, 1.0, 0.98);
	float r = length(UV);
	if (part.r < 0.2) { // it falls: the further down, the faster, so the pattern goes by the time that the water has fallen
		float half_width = part.b * 100.0;
		float x = UV.x * half_width;
		float time = sqrt(UV.y + 5.0);
		float down = time * 0.80 - clock * 4.20;
		float body = noise(vec2(at.x * 0.30, down)) * 0.55 + noise(vec2(at.x * 0.75 + 31.0, time * 1.20 - clock * 6.30)) * 0.45;
		body += UV.y * 0.0007 - 0.12 * smoothstep(0.55, 1.0, abs(UV.x));
		vec3 color = mix(deep, middle, smoothstep(0.24, 0.44, body));
		color = mix(color, light, smoothstep(0.47, 0.55, body));
		color = mix(color, white, smoothstep(0.62, 0.69, body));
		color = mix(color, light, smoothstep(5.0, 0.0, UV.y) * 0.8); // where it goes over the edge
		float edge = half_width - abs(x) + (noise(vec2(sign(x) * 9.0, down * 2.0)) - 0.7) * 5.0;
		COLOR = vec4(color, smoothstep(0.0, 1.3, edge) * 0.97);
	} else if (part.r < 0.5) { // foam where it lands: it boils up and drifts away from there
		float churn = noise(at * vec2(0.13, 0.24) + vec2(0.0, -clock * 0.90)) * 0.5 + noise(at * vec2(0.27, 0.5) + vec2(clock * 0.40, -clock * 1.30)) * 0.5;
		float foam = churn * 0.85 + 0.24 - r;
		COLOR = vec4(mix(light, white, smoothstep(0.14, 0.3, foam)), smoothstep(0.0, 0.07, foam) * 0.95);
	} else { // spray
		float cloud = noise(at * 0.045 + vec2(clock * 0.07, clock * 0.25)) * 0.65 + noise(at * 0.11 + vec2(0.0, clock * 0.45)) * 0.35;
		COLOR = vec4(0.80, 0.94, 0.93, smoothstep(1.0, 0.15, r) * smoothstep(0.2, 0.75, cloud) * 0.42);
	}
}
