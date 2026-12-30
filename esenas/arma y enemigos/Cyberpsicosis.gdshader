shader_type canvas_item;
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);   // x,y = esquina mínima, z,w = esquina máxima (en UV)
uniform sampler2D noise_tex : repeat_enable;
uniform float pad = 24.0;               // margen extra (px) donde pueden aparecer las copias
uniform float velocidad = 1.5;          // ciclos por segundo de cada copia
uniform float prob = 0.5;               // 0 a 1: qué tan seguido aparece cada copia
uniform vec4 tinte : source_color = vec4(1.0, 0.1, 0.1, 1.0);
uniform float fuerza_glitch = 0.03;     // cuánto se cortan en franjas las copias
const int COPIAS = 4;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}
vec4 muestra(sampler2D tex, vec2 uv) {
	if (uv.x < region.x || uv.x > region.z || uv.y < region.y || uv.y > region.w) return vec4(0.0);
	return texture(tex, uv);
}

void vertex() {
	vec2 centro = (region.xy + region.zw) * 0.5;
	vec2 dir = step(centro, UV) * 2.0 - 1.0;        // -1 o 1 según la esquina
	VERTEX += dir * pad;
	UV += dir * pad * TEXTURE_PIXEL_SIZE;
}

void fragment() {
	vec4 base = muestra(TEXTURE, UV);
	vec4 acc = vec4(0.0);

	for (int i = 0; i < COPIAS; i++) {
		float fi = float(i);
		float t = TIME * velocidad + fi * 0.37;
		float ciclo = floor(t);
		float fase = fract(t);                      // 0 al nacer, 1 al morir

		float vive = step(1.0 - prob, hash(vec2(ciclo, fi)));   // ¿esta copia existe en este ciclo?
		vec2 desp = (vec2(hash(vec2(ciclo, fi + 10.0)), hash(vec2(ciclo, fi + 20.0))) - 0.5) * 2.0 * pad;

		// franjas cortadas, con tu noise_tex
		float n = texture(noise_tex, vec2(UV.y * 0.7, TIME * 0.5 + fi)).r;
		vec2 uv_c = UV - desp * TEXTURE_PIXEL_SIZE + vec2((n - 0.5) * fuerza_glitch, 0.0);

		vec4 c = muestra(TEXTURE, uv_c);
		c.rgb = tinte.rgb;                           // silueta roja
		c.a *= vive * (1.0 - fase) * 0.6;            // se desvanece mientras vive

		acc.rgb = mix(acc.rgb, c.rgb, c.a);
		acc.a = max(acc.a, c.a);
	}

	COLOR.rgb = mix(acc.rgb, base.rgb, base.a);     // el sprite real va delante de las copias
	COLOR.a = max(acc.a, base.a);
}
