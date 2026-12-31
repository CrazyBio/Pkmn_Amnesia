shader_type canvas_item;
// The river. It flows down the map along the same line as river_x in kindle.gd.

uniform float clock; // starts again after WATER_ROUND seconds (kindle_view.gd), when every pattern here has gone round
const float HALF_WIDTH = 52.0;
varying vec2 at;

float river_x(float y) {
	return 1400.0 + 42.0 * sin(y * 0.0058 + 0.6) + 14.0 * sin(y * 0.017);
}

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
}

void fragment() {
	float across = at.x - river_x(at.y);
	float edge = HALF_WIDTH - abs(across) + (noise(vec2(at.y * 0.09, sign(across) * 9.0)) - 0.5) * 7.0;
	// The same speed from bank to bank: anything else pulls the pattern apart, a little more every second.
	float down = at.y - clock * 46.0;
	float waves = noise(vec2(across * 0.11, down * 0.035)) * 0.6 + noise(vec2(across * 0.23 + 7.0, down * 0.075)) * 0.4;
	vec3 color = mix(vec3(0.17, 0.42, 0.45), vec3(0.06, 0.21, 0.27), smoothstep(2.0, 38.0, edge));
	color = mix(color, vec3(0.20, 0.47, 0.51), smoothstep(0.5, 0.75, waves) * 0.7);
	// Light on the crests, and foam where the water runs along the bank.
	float line = smoothstep(0.035, 0.0, abs(waves - 0.62)) * smoothstep(0.35, 0.7, noise(vec2(across * 0.05, down * 0.02 + 20.0)));
	color = mix(color, vec3(0.66, 0.87, 0.85), line * 0.75);
	float foam = smoothstep(7.0, 2.0, edge + noise(vec2(at.y * 0.16 - clock * 2.4, across * 0.1)) * 6.0);
	color = mix(color, vec3(0.72, 0.88, 0.85), foam * 0.6);
	COLOR = vec4(color, smoothstep(0.0, 1.2, edge));
}
