// FolgaOt - neblina dos pantanos: nuvens baixas e lentas em cima do mapa
uniform float u_Time;
uniform sampler2D u_Tex0;
varying vec2 v_TexCoord;
uniform vec2 u_WalkOffset;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ruido(vec2 p)
{
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p)
{
	float v = 0.0, a = 0.5;
	for (int k = 0; k < 4; k++) {
		v += a * ruido(p);
		p *= 2.0;
		a *= 0.5;
	}
	return v;
}

void main(void)
{
	vec3 jogo = texture2D(u_Tex0, v_TexCoord).rgb;
	vec2 p = (v_TexCoord + u_WalkOffset) * vec2(4.0, 3.0);
	float n = fbm(p + vec2(u_Time * 0.03, u_Time * 0.015));
	float nevoa = smoothstep(0.35, 0.85, n) * 0.55;
	vec3 cor = mix(jogo * vec3(0.92, 0.96, 0.92), vec3(0.78, 0.82, 0.78), nevoa);
	gl_FragColor = vec4(cor, 1.0);
}
