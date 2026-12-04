shader_type canvas_item;

// 0: o disco que enche o retângulo; 1: a pílula das moedas (o disco à esquerda e a
// cápsula); 2: o retângulo com os dois lados cortados por círculos. `hole` fura o
// meio do disco, para o aro ficar por cima do que está dentro dele.
uniform int shape = 0;
uniform vec2 box = vec2(100.0);
uniform float outline = 0.0;
uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform bool gold = false;
uniform vec4 fill : source_color = vec4(1.0);
uniform vec4 gold_a : source_color = vec4(1.0);
uniform vec4 gold_b : source_color = vec4(1.0);
uniform vec4 gold_c : source_color = vec4(1.0);
uniform vec4 gold_d : source_color = vec4(1.0);
uniform float capsule_top = 0.0;
uniform float capsule_height = 0.0;
uniform vec3 cut_left = vec3(0.0);
uniform vec3 cut_right = vec3(0.0);
uniform float hole = 0.0;

float circle(vec2 p, vec2 c, float r) {
	return length(p - c) - r;
}

float capsule(vec2 p, vec2 a, vec2 b, float r) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) - r;
}

float rect(vec2 p, vec2 size) {
	vec2 d = abs(p - size * 0.5) - size * 0.5;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

float sdf(vec2 p) {
	if (shape == 0) {
		return circle(p, box * 0.5, min(box.x, box.y) * 0.5);
	}
	if (shape == 1) {
		float r = box.y * 0.5;
		float half_h = capsule_height * 0.5;
		float y = capsule_top + half_h;
		return min(circle(p, vec2(r), r), capsule(p, vec2(r, y), vec2(box.x - half_h, y), half_h));
	}
	float d = max(rect(p, box), -circle(p, cut_left.xy, cut_left.z));
	return max(d, -circle(p, cut_right.xy, cut_right.z));
}

vec4 body_color(float t) {
	if (!gold) {
		return fill;
	}
	if (t < 0.5) {
		return mix(gold_a, gold_b, t * 2.0);
	}
	return mix(gold_c, gold_d, (t - 0.5) * 2.0);
}

void fragment() {
	vec2 p = UV * box;
	float d = sdf(p);
	float aa = max(fwidth(d), 0.0001);
	float inside = 1.0 - smoothstep(-aa * 0.5, aa * 0.5, d);
	float ring = outline > 0.0 ? smoothstep(-outline - aa * 0.5, -outline + aa * 0.5, d) : 0.0;
	if (hole > 0.0) {
		float h = hole - length(p - box * 0.5);
		inside *= 1.0 - smoothstep(-aa * 0.5, aa * 0.5, h);
		if (outline > 0.0) {
			ring = max(ring, smoothstep(-outline - aa * 0.5, -outline + aa * 0.5, h));
		}
	}
	vec4 color = mix(body_color(UV.y), outline_color, ring);
	COLOR = vec4(color.rgb, color.a * inside);
}
