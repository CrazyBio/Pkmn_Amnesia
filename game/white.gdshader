shader_type canvas_item;
// A Pokémon that turns to light: everything of it takes one colour.
uniform float amount = 0.0;
uniform vec3 light = vec3(1.0);

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, light, amount);
}
