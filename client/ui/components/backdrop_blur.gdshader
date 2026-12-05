shader_type canvas_item;
// O desfoque do que está atrás (a Home atrás da Loja, hub-start/16): a média de 5 x 5
// amostras num nível pequeno dos mipmaps da tela.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float lod = 4.0;

void fragment() {
	vec2 step = SCREEN_PIXEL_SIZE * exp2(lod);
	vec3 sum = vec3(0.0);
	float weight = 0.0;
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			float k = exp(-float(x * x + y * y) / 4.0);
			sum += textureLod(screen_tex, SCREEN_UV + vec2(float(x), float(y)) * step, lod).rgb * k;
			weight += k;
		}
	}
	COLOR = vec4(sum / weight, 1.0);
}
