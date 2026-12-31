shader_type canvas_item;
// A tree in the wind: the crown leans with the gusts and its leaves flutter. The trunk stays put.

uniform float clock;
uniform float phase;

void vertex() {
	float h = clamp((-VERTEX.y - 22.0) / 90.0, 0.0, 1.2);
	float gust = 0.5 + 0.5 * sin(clock * 1.25 + phase);
	VERTEX.x += h * h * gust * 5.0 + h * sin(clock * 3.1 + VERTEX.y * 0.17 + VERTEX.x * 0.11 + phase) * (0.5 + gust * 0.9);
	VERTEX.y += h * sin(clock * 2.3 + VERTEX.x * 0.13 + phase) * 0.6;
}
