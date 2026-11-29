shader_type canvas_item;
// O foco de luz da escolha do inicial (hub-start/08): escurece a ilha, menos os círculos
// de `spots` (x, y e raio, no espaço do retângulo), em degraus do pixel da arte.

uniform vec2 rect_size;
uniform vec3 spots[4];
uniform int count = 0;
uniform float dim = 0.45;
uniform float pixel = 3.0;
uniform vec4 shade : source_color;

void fragment() {
	vec2 p = (floor(UV * rect_size / pixel) + 0.5) * pixel;
	float lit = 0.0;
	for (int i = 0; i < count; i++) {
		vec2 d = (p - spots[i].xy) * vec2(1.0, 1.35);
		lit = max(lit, 1.0 - smoothstep(spots[i].z * 0.45, spots[i].z, length(d)));
	}
	lit = floor(lit * 4.0 + 0.5) / 4.0;
	COLOR = vec4(shade.rgb, dim * (1.0 - lit));
}
