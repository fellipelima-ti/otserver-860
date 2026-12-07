// FolgaOt - chuva: riscos de chuva em diagonal (2 camadas) e o tempo um pouco mais escuro
uniform float u_Time;
uniform sampler2D u_Tex0;
varying vec2 v_TexCoord;
uniform vec2 u_WalkOffset;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

float camada(vec2 uv, float escala, float velocidade)
{
	uv.x += uv.y * 0.25;            // inclinacao da chuva
	uv *= vec2(escala * 1.6, escala * 0.25);
	uv.y += u_Time * velocidade;
	vec2 celula = floor(uv);
	vec2 dentro = fract(uv);
	float r = hash(celula);
	if (r < 0.75) return 0.0;
	float x = abs(dentro.x - (0.3 + 0.4 * hash(celula + 1.3)));
	float risco = smoothstep(0.06, 0.0, x) * smoothstep(0.0, 0.25, dentro.y) * smoothstep(1.0, 0.6, dentro.y);
	return risco;
}

void main(void)
{
	vec4 jogo = texture2D(u_Tex0, v_TexCoord);
	vec2 uv = v_TexCoord + u_WalkOffset;
	uv.x *= 1.33;
	float chuva = camada(uv, 22.0, 9.0) * 0.55 + camada(uv, 34.0, 7.0) * 0.35;
	vec3 cor = jogo.rgb * vec3(0.80, 0.84, 0.92);            // ceu nublado
	cor = mix(cor, vec3(0.80, 0.86, 0.95), clamp(chuva, 0.0, 1.0));
	gl_FragColor = vec4(cor, 1.0);
}
