shader_type canvas_item;
// The shadows on the ground. The picture of them is white where there is shadow, however many lie on top of each other.

uniform float strength;

void fragment() {
	COLOR = vec4(0.01, 0.04, 0.09, texture(TEXTURE, UV).r * strength);
}
