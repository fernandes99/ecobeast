shader_type canvas_item;
// O tempo por cima do mapa (.specs/weather/architecture.md#o-desenho), no grid do pixel
// da arte: sombra das nuvens e tons no chão, depois o que cai, depois as nuvens e a
// neblina. Só mistura por cima, sem ler a tela, para o filtro da hora vir depois.

uniform vec2 rect_size = vec2(1.0);
uniform vec2 art_origin = vec2(0.0);
uniform float art_scale = 1.0;
// O Domador, em pixels da arte: a neblina abre em volta dele.
uniform vec2 player = vec2(0.0);
uniform bool has_player = false;
uniform float clock = 0.0;
uniform vec2 wind_dir = vec2(1.0, 0.25);

uniform float cloud_cover = 0.0;
uniform float cloud_dark = 0.0;
uniform float sun = 0.0;
uniform float rain = 0.0;
uniform float snow = 0.0;
uniform float fog = 0.0;
uniform float wind = 0.0;
uniform float sand = 0.0;

const float CLOUD_SCALE = 0.011;
const float CLOUD_DRIFT = 5.0;
const vec2 SHADOW_OFFSET = vec2(-34.0, -46.0);
const vec3 SHADOW = vec3(0.07, 0.09, 0.16);
const vec3 CLOUD = vec3(0.96, 0.97, 1.0);
const vec3 STORM_CLOUD = vec3(0.55, 0.58, 0.66);
const vec3 GLOOM = vec3(0.30, 0.34, 0.42);
const vec3 SUNLIGHT = vec3(1.0, 0.82, 0.45);
const vec3 RAIN = vec3(0.80, 0.88, 1.0);
const vec3 SNOW = vec3(1.0, 1.0, 1.0);
const vec3 FOG = vec3(0.84, 0.87, 0.92);
const vec3 SAND = vec3(0.86, 0.70, 0.42);
const vec3 SAND_STREAK = vec3(0.95, 0.83, 0.58);
const vec3 LEAF_A = vec3(0.42, 0.62, 0.27);
const vec3 LEAF_B = vec3(0.70, 0.52, 0.25);

// Sem seno: o seno de números grandes perde precisão na placa de vídeo e faz blocos.
float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.55 + noise(p * 2.03 + 17.0) * 0.3 + noise(p * 4.1 + 41.0) * 0.15;
}

// 0, 0.5 ou 1: a borda da nuvem em dois degraus, como pixel art.
float cloud_at(vec2 art) {
	if (cloud_cover <= 0.0) {
		return 0.0;
	}
	vec2 p = (art - wind_dir * clock * CLOUD_DRIFT) * CLOUD_SCALE;
	float n = fbm(p);
	float edge = 0.7 - cloud_cover * 0.3;
	return step(edge, n) * 0.5 + step(edge + 0.06, n) * 0.5;
}

vec4 over(vec4 below, vec3 color, float alpha) {
	float a = clamp(alpha, 0.0, 1.0);
	float out_a = a + below.a * (1.0 - a);
	if (out_a <= 0.0) {
		return vec4(0.0);
	}
	return vec4((color * a + below.rgb * below.a * (1.0 - a)) / out_a, out_a);
}

// Riscos de 1 pixel caindo na diagonal do vento, em três camadas de velocidade.
float rain_at(vec2 art) {
	float hit = 0.0;
	for (int layer = 0; layer < 3; layer++) {
		float fl = float(layer);
		float slant = wind_dir.x * (0.35 + 0.1 * fl);
		float speed = 150.0 + 60.0 * fl;
		float column = floor(art.x - art.y * slant);
		float h = hash(vec2(column, fl * 7.0));
		if (h > rain * (0.22 + 0.08 * fl)) {
			continue;
		}
		float period = 70.0 + 30.0 * hash(vec2(column, fl + 3.0));
		float y = fract((art.y - clock * speed) / period + hash(vec2(column, fl + 11.0)));
		hit = max(hit, step(y * period, 4.0 + 2.0 * fl) * (0.55 + 0.15 * fl));
	}
	return hit;
}

// Respingos: um pontinho que abre em cruz e some, cada um na sua hora.
float splash_at(vec2 art) {
	vec2 cell = floor(art / 9.0);
	if (hash(cell + 5.0) > rain * 0.5) {
		return 0.0;
	}
	vec2 spot = cell * 9.0 + floor(vec2(hash(cell + 1.0), hash(cell + 2.0)) * 7.0) + 1.0;
	float phase = fract(clock * 1.3 + hash(cell + 3.0));
	if (phase > 0.16) {
		return 0.0;
	}
	vec2 d = abs(art - spot);
	float size = phase < 0.07 ? 0.0 : 1.0;
	return (d.x + d.y <= size && max(d.x, d.y) <= size) ? 0.8 : 0.0;
}

// Flocos de 1 pixel (e 2 na camada da frente) caindo devagar e balançando.
float snow_at(vec2 art) {
	float hit = 0.0;
	for (int layer = 0; layer < 2; layer++) {
		float fl = float(layer);
		float cell_size = 10.0 + 6.0 * fl;
		vec2 p = art + vec2(-clock * wind_dir.x * (6.0 + 6.0 * fl), -clock * (12.0 + 10.0 * fl));
		vec2 cell = floor(p / cell_size);
		if (hash(cell + fl * 13.0) > snow * 0.7) {
			continue;
		}
		vec2 local = p - cell * cell_size;
		vec2 flake = floor(vec2(hash(cell + 4.0), hash(cell + 9.0)) * (cell_size - 3.0)) + 1.0;
		flake.x += floor(sin(clock * 1.7 + hash(cell) * 6.28) * 1.5);
		vec2 d = floor(local) - flake;
		float size = fl;
		if (d.x >= 0.0 && d.y >= 0.0 && d.x <= size && d.y <= size) {
			hit = max(hit, 0.85);
		}
	}
	return hit;
}

// Folhas e poeira cruzando rápido na direção do vento.
vec4 leaf_at(vec2 art) {
	vec2 p = art - wind_dir * clock * 110.0;
	vec2 cell = floor(p / 26.0);
	if (hash(cell + 21.0) > wind * 0.35) {
		return vec4(0.0);
	}
	vec2 local = floor(p - cell * 26.0);
	vec2 leaf = floor(vec2(hash(cell + 22.0), hash(cell + 23.0)) * 22.0) + 2.0;
	leaf.y += floor(sin(clock * 6.0 + hash(cell) * 6.28) * 2.0);
	vec2 d = local - leaf;
	if (d.y == 0.0 && (d.x == 0.0 || d.x == 1.0)) {
		return vec4(hash(cell + 24.0) > 0.5 ? LEAF_A : LEAF_B, 0.9);
	}
	return vec4(0.0);
}

// Riscos curtos de areia, de 1 pixel de altura, voando com o vento.
float sand_at(vec2 art) {
	vec2 p = art - vec2(wind_dir.x, 0.0) * clock * 150.0;
	float row = floor(p.y / 3.0);
	float cell = floor(p.x / 30.0);
	vec2 key = vec2(cell, row);
	if (hash(key + 31.0) > sand * 0.45 || mod(floor(p.y), 3.0) != 0.0) {
		return 0.0;
	}
	float start = floor(hash(key + 32.0) * 14.0);
	float length = 5.0 + floor(hash(key + 33.0) * 9.0);
	float x = floor(p.x - cell * 30.0);
	return step(start, x) * step(x, start + length);
}

void fragment() {
	// FRAGCOORD é da janela; com o stretch canvas_items, o ponto vem do UV.
	vec2 art = floor((UV * rect_size - art_origin) / art_scale) + 0.5;
	vec4 col = vec4(0.0);

	col = over(col, GLOOM, cloud_dark * 0.22);
	col = over(col, SUNLIGHT, sun * 0.14);
	if (sun > 0.0) {
		float ray = noise(vec2((art.x + art.y * 0.6) / 34.0 + clock * 0.05, 0.0));
		col = over(col, SUNLIGHT, sun * (step(0.62, ray) * 0.06 + step(0.78, ray) * 0.06));
	}
	col = over(col, SAND, sand * 0.22);
	float shadow = cloud_at(art - SHADOW_OFFSET);
	col = over(col, SHADOW, shadow * (0.24 + 0.12 * cloud_dark) * min(cloud_cover * 1.6, 1.0));

	if (rain > 0.0) {
		col = over(col, RAIN, splash_at(art) * min(rain * 1.4, 1.0));
		col = over(col, RAIN, rain_at(art) * min(rain * 1.4, 1.0));
	}
	if (snow > 0.0) {
		col = over(col, SNOW, snow_at(art) * min(snow * 1.4, 1.0));
	}
	if (wind > 0.0) {
		vec4 leaf = leaf_at(art);
		col = over(col, leaf.rgb, leaf.a * min(wind * 1.4, 1.0));
	}
	if (sand > 0.0) {
		col = over(col, SAND_STREAK, sand_at(art) * min(sand * 1.2, 1.0) * 0.75);
	}

	float cloud = cloud_at(art);
	col = over(col, mix(CLOUD, STORM_CLOUD, cloud_dark), cloud * 0.42 * min(cloud_cover * 1.6, 1.0));

	if (fog > 0.0) {
		float mist = 0.35 + 0.65 * fbm((art + vec2(clock * 4.0, 0.0)) * 0.018);
		float open = 1.0;
		if (has_player) {
			open = smoothstep(28.0, 150.0, distance(art, player));
		}
		float thick = fog * mist * (0.25 + 0.55 * open);
		col = over(col, FOG, floor(thick * 6.0) / 6.0);
	}
	COLOR = col;
}
