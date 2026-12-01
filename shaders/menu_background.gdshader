shader_type canvas_item;
render_mode unshaded;

float hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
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
	for (int i = 0; i < 5; i++) {
		value += amplitude * value_noise(p);
		p = p * 2.02 + vec2(11.3, 5.7);
		amplitude *= 0.5;
	}
	return value;
}

void fragment() {
	vec2 uv = UV;
	vec3 base = mix(vec3(0.024, 0.020, 0.018), vec3(0.042, 0.036, 0.030), smoothstep(0.0, 1.0, uv.y));

	float drift = TIME * 0.018;
	float smoke_a = fbm(uv * vec2(5.5, 3.8) + vec2(drift, -drift * 0.6));
	float smoke_b = fbm(uv * vec2(10.0, 6.5) - vec2(drift * 1.2, drift * 0.45));
	float smoke = smoothstep(0.32, 0.86, mix(smoke_a, smoke_b, 0.4));
	base += vec3(0.055, 0.044, 0.034) * smoke * 0.55;

	// Warm ember glow behind the title block (left)
	float ember_glow = exp(-length((uv - vec2(0.24, 0.34)) * vec2(1.35, 1.55)) * 2.4);
	base += vec3(0.835, 0.224, 0.0) * ember_glow * 0.14;

	// Subtle moss glow behind the live pixel-art board preview (right)
	float moss_glow = exp(-length((uv - vec2(0.76, 0.50)) * vec2(1.25, 1.30)) * 2.1);
	base += vec3(0.11, 0.22, 0.09) * moss_glow * 0.24;
	base += vec3(0.835, 0.224, 0.0) * exp(-length((uv - vec2(0.75, 0.50)) * vec2(1.7, 1.7)) * 3.0) * 0.07;

	// Soft atmospheric vignette framing the composition
	float vignette = smoothstep(0.38, 1.02, length((uv - 0.5) * vec2(1.18, 1.0)));
	base *= 1.0 - vignette * 0.68;

	COLOR = vec4(base, 1.0);
}
