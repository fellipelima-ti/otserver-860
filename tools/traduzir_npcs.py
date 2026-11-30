#!/usr/bin/env python3
"""
FolgaOt - traduz as falas dos NPCs para portugues (lista em tools/traducao_npcs.json).

Uso (na pasta do servidor):  python3 tools/traduzir_npcs.py
- data/npc/*.xml: troca saudacoes, despedidas e mensagens de loja (parametros message_*).
- data/npc/scripts/**/*.lua: troca as falas exatas entre aspas.
Pode rodar de novo: o que ja esta traduzido nao muda.
"""
import glob
import json
import re
from xml.sax.saxutils import escape

T = json.load(open('tools/traducao_npcs.json', encoding='utf-8'))


def lua_literal(texto, aspa):
	# escapa a aspa usada na string (sem escapar duas vezes)
	texto = re.sub(r"(?<!\\)" + re.escape(aspa), "\\\\" + aspa, texto)
	return aspa + texto + aspa


def main():
	nx = ns = 0
	for f in glob.glob('data/npc/*.xml'):
		s = open(f, encoding='latin-1').read()
		def troca(m):
			v = m.group(2)
			if v in T['xml']:
				return m.group(1) + escape(T['xml'][v], {'"': '&quot;'}) + '"'
			return m.group(0)
		s2, n = re.subn(r'(<parameter\s+key="message_[a-z_]+"\s+value=")([^"]*)"', troca, s, flags=re.I)
		if s2 != s:
			open(f, 'w', encoding='latin-1').write(s2)
			nx += sum(1 for _ in re.finditer(r'message_', s)) and 1
	for f in glob.glob('data/npc/scripts/**/*.lua', recursive=True):
		s = open(f, encoding='latin-1').read()
		s2 = s
		for en, pt in T['scripts'].items():
			for aspa in ('"', "'"):
				orig = aspa + en + aspa
				if orig in s2:
					s2 = s2.replace(orig, lua_literal(pt, aspa))
		if s2 != s:
			open(f, 'w', encoding='latin-1').write(s2)
			ns += 1
	print('arquivos XML alterados: %d, scripts alterados: %d' % (nx, ns))


if __name__ == '__main__':
	main()
