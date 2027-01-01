shader_type canvas_item;
// Grass in the wind. Tufts bend away from the player's feet. INSTANCE_CUSTOM is x, y on the map and a random number.

uniform float clock;
uniform vec2 player;
uniform sampler2D shade : filter_linear, repeat_disable; // the picture of the shadows, see shadows.gd
uniform float shaded;

void vertex() {
	float h = clamp(-VERTEX.y / 12.0, 0.0, 1.4);
	vec2 at = INSTANCE_CUSTOM.xy;
	// Gusts roll over the map from left to right; each tuft also trembles on its own.
	float gust = 0.5 + 0.5 * sin(at.x * 0.012 + at.y * 0.007 - clock * 1.25 + sin(at.y * 0.013) * 1.5);
	float tremble = sin(clock * (2.2 + INSTANCE_CUSTOM.z) + INSTANCE_CUSTOM.z * 40.0);
	vec2 away = (at - player) * vec2(1.0, 1.6);
	float near = 1.0 - smoothstep(5.0, 24.0, length(away));
	VERTEX.x += h * h * (gust * gust * 3.4 + tremble * (0.4 + gust * 0.5) + clamp(away.x / 6.0, -1.0, 1.0) * near * 7.0);
	VERTEX.y += h * (gust * 0.7 + near * 4.5);
	COLOR.rgb *= mix(0.55, 1.2, h / 1.4) + gust * h * 0.12;
}

void fragment() {
	if (shaded > 0.0) {
		COLOR.rgb *= 1.0 - texture(shade, SCREEN_UV).r * shaded * 1.1;
	}
}
