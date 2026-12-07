// FolgaOt - neve: flocos brancos caindo em 3 camadas (perto, meio, longe)
uniform float u_Time;
uniform sampler2D u_Tex0;
varying vec2 v_TexCoord;
uniform vec2 u_WalkOffset;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float camada(vec2 uv, float escala, float velocidade, float tamanho)
{
	uv *= escala;
	uv.y -= u_Time * velocidade;
	uv.x += sin(uv.y * 0.7 + u_Time * 0.5) * 0.25;
	vec2 celula = floor(uv);
	vec2 dentro = fract(uv);
	float r = hash(celula);
	if (r < 0.55) return 0.0;
	vec2 centro = vec2(hash(celula + 3.1), hash(celula + 7.7)) * 0.6 + 0.2;
	float d = length(dentro - centro);
	return smoothstep(tamanho, tamanho * 0.3, d);
}

void main(void)
{
	vec4 jogo = texture2D(u_Tex0, v_TexCoord);
	vec2 uv = v_TexCoord + u_WalkOffset;
	uv.x *= 1.33;
	float neve = camada(uv, 9.0, 0.35, 0.10) * 0.9 + camada(uv, 15.0, 0.25, 0.09) * 0.65 + camada(uv, 24.0, 0.18, 0.08) * 0.45;
	vec3 cor = mix(jogo.rgb, vec3(0.96, 0.98, 1.0), clamp(neve, 0.0, 1.0));
	cor = mix(cor, cor * vec3(0.92, 0.96, 1.05), 0.35); // ar frio, puxado para o azul
	gl_FragColor = vec4(cor, 1.0);
}
