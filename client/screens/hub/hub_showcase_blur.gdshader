shader_type canvas_item;
// O fundo desfocado da vitrine da Home (hub-start/31).

uniform float lod = 2.0;

void fragment() {
	vec2 step = TEXTURE_PIXEL_SIZE * exp2(lod);
	vec4 sum = vec4(0.0);
	float weight = 0.0;
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			float k = exp(-float(x * x + y * y) / 4.0);
			sum += textureLod(TEXTURE, clamp(UV + vec2(float(x), float(y)) * step, vec2(0.0), vec2(1.0)), lod) * k;
			weight += k;
		}
	}
	COLOR = sum / weight;
}
