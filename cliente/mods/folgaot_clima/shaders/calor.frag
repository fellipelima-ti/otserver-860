// FolgaOt - calor do deserto: o ar treme de leve e a luz fica mais quente
uniform float u_Time;
uniform sampler2D u_Tex0;
varying vec2 v_TexCoord;
uniform vec2 u_WalkOffset;

void main(void)
{
	vec2 uv = v_TexCoord;
	vec2 p = (uv + u_WalkOffset) * 18.0;
	float onda = sin(p.y * 1.7 + u_Time * 2.2) * 0.5 + sin(p.x * 1.3 + p.y * 0.6 + u_Time * 1.5) * 0.5;
	uv.x += onda * 0.0016;
	uv.y += onda * 0.0010;
	vec3 cor = texture2D(u_Tex0, uv).rgb;
	cor *= vec3(1.07, 1.0, 0.88);      // tom quente
	cor = mix(cor, vec3(1.0, 0.9, 0.7), 0.05);
	gl_FragColor = vec4(cor, 1.0);
}
