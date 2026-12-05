shader_type canvas_item;
// O desfoque da ilha na Home azul (hub-start/18): cheio no alto, sumindo até 47% da tela e
// voltando cheio no pé, como a máscara do frame do Figma.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float lod = 2.5;
uniform float clear_at = 0.466;
uniform float full_at = 0.986;

void fragment() {
	float y = SCREEN_UV.y;
	float amount = y < clear_at ? 1.0 - y / clear_at : clamp((y - clear_at) / (full_at - clear_at), 0.0, 1.0);
	vec2 step = SCREEN_PIXEL_SIZE * exp2(lod);
	vec3 sum = vec3(0.0);
	float weight = 0.0;
	for (int x = -2; x <= 2; x++) {
		for (int y2 = -2; y2 <= 2; y2++) {
			float k = exp(-float(x * x + y2 * y2) / 4.0);
			sum += textureLod(screen_tex, SCREEN_UV + vec2(float(x), float(y2)) * step, lod).rgb * k;
			weight += k;
		}
	}
	vec3 sharp = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
	COLOR = vec4(mix(sharp, sum / weight, smoothstep(0.0, 1.0, amount)), 1.0);
}
