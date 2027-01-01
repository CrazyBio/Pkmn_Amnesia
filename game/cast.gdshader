shader_type canvas_item;
// Lays a standing picture flat on the ground, away from the sun. Its foot is at 0, 0. Only the shape counts.

uniform vec2 sun; // where the shadow of something one unit high ends

void vertex() {
	float h = -VERTEX.y;
	VERTEX = vec2(VERTEX.x + h * sun.x, h * sun.y);
}

void fragment() {
	COLOR = vec4(1.0, 1.0, 1.0, COLOR.a);
}
