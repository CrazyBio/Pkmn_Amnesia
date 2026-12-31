shader_type canvas_item;
// The flame of a torch. Its foot stays on the wood, the tip licks about.

uniform float clock;
uniform float phase;

void vertex() {
	float h = clamp(-VERTEX.y / 18.0, 0.0, 1.3);
	VERTEX.y *= 0.92 + 0.13 * sin(clock * 9.0 + phase) + 0.05 * sin(clock * 15.0 + phase * 2.0);
	VERTEX.x += h * h * (sin(clock * 6.0 + phase) * 2.2 + sin(clock * 11.0 + phase * 1.7 + h * 2.0) * 1.1);
}