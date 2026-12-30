shader_type canvas_item;

uniform sampler2D noise_tex : repeat_enable;
uniform vec2 scroll_speed = vec2(0.05, 0.0);

void fragment() {
	vec2 uv = fract(UV + scroll_speed * TIME);
	float n = texture(noise_tex, uv).r;

	// Example: use noise as alpha or mix with your sprite
	vec4 tex = texture(TEXTURE, UV);
	COLOR = vec4(tex.rgb * n, tex.a);
}