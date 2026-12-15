shader_type canvas_item;
// O escurecer do tutorial (tutorial/03): a tela toda escura, menos o retângulo de cantos
// redondos `hole` (x, y, largura e altura, no espaço do retângulo), com uma borda que pulsa.

uniform vec2 rect_size;
uniform vec4 hole = vec4(0.0);
uniform float radius = 18.0;
uniform float dim = 0.65;
uniform vec4 shade : source_color;
uniform vec4 border_color : source_color;
uniform float border = 4.0;
uniform float pulse_speed = 3.0;

float rounded_box(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + vec2(r);
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 p = UV * rect_size;
	vec4 color = vec4(shade.rgb, dim);
	if (hole.z > 0.0 && hole.w > 0.0) {
		vec2 half_size = hole.zw * 0.5;
		float r = min(radius, min(half_size.x, half_size.y));
		float d = rounded_box(p - hole.xy - half_size, half_size, r);
		float open = 1.0 - smoothstep(-1.0, 1.0, d);
		float glow = 0.55 + 0.45 * sin(TIME * pulse_speed);
		float ring = (1.0 - smoothstep(border - 1.0, border + 1.0, d)) * smoothstep(-1.0, 1.0, d);
		color = mix(color, vec4(border_color.rgb, border_color.a * glow), ring);
		color.a *= 1.0 - open;
	}
	COLOR = color;
}
