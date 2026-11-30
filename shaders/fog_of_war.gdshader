shader_type canvas_item;
render_mode unshaded;

uniform sampler2D fog_mask : filter_linear, repeat_disable;
uniform vec4 unexplored_color : source_color = vec4(0.008, 0.010, 0.015, 1.0);
uniform vec4 explored_color : source_color = vec4(0.020, 0.028, 0.038, 1.0);
uniform vec2 arena_tiles = vec2(10.0, 10.0);
uniform float shadow_blur_tiles : hint_range(0.05, 1.0) = 0.36;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 4; i++) {
		value += amplitude * value_noise(p);
		p = p * 2.03 + vec2(19.1, 7.7);
		amplitude *= 0.5;
	}
	return value;
}

void fragment() {
	vec2 texel = (1.0 / max(arena_tiles, vec2(1.0))) * shadow_blur_tiles;

	// 9-tap weighted blur so visible-to-fog borders fade smoothly like a soft shadow
	vec4 s_c  = texture(fog_mask, UV);
	vec4 s_n  = texture(fog_mask, UV + vec2(0.0, -texel.y));
	vec4 s_s  = texture(fog_mask, UV + vec2(0.0,  texel.y));
	vec4 s_w  = texture(fog_mask, UV + vec2(-texel.x, 0.0));
	vec4 s_e  = texture(fog_mask, UV + vec2( texel.x, 0.0));
	vec4 s_nw = texture(fog_mask, UV + vec2(-texel.x, -texel.y));
	vec4 s_ne = texture(fog_mask, UV + vec2( texel.x, -texel.y));
	vec4 s_sw = texture(fog_mask, UV + vec2(-texel.x,  texel.y));
	vec4 s_se = texture(fog_mask, UV + vec2( texel.x,  texel.y));

	vec4 blurred = s_c * 0.24
		+ (s_n + s_s + s_w + s_e) * 0.12
		+ (s_nw + s_ne + s_sw + s_se) * 0.07;

	float shadow_alpha = smoothstep(0.02, 0.96, blurred.a);
	if (shadow_alpha < 0.005) {
		discard;
	}

	vec2 smoke_uv = UV * arena_tiles * 0.55;
	float drift = TIME * 0.030;
	float n = fbm(smoke_uv + vec2(drift, -drift * 0.7));
	n = mix(n, fbm(smoke_uv * 2.3 - vec2(drift * 1.4, drift)), 0.45);

	vec4 fog_color = mix(explored_color, unexplored_color, blurred.r);
	fog_color.rgb += (n - 0.5) * 0.022;
	fog_color.a = mix(0.84, 0.97, n) * shadow_alpha;
	COLOR = fog_color;
}
