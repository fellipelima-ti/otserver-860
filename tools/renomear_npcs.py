#!/usr/bin/env python3
"""
FolgaOt - renomeia NPCs e troca as falas deles (lista em tools/npcs_folgaot.json).

Uso (na pasta do servidor):  python3 tools/renomear_npcs.py
Depois gere os spawns de novo com tools/juntar_spawns_casas.py (ele usa a mesma lista).

Para cada NPC da lista:
- data/npc/<antigo>.xml vira data/npc/<novo>.xml, com o novo nome;
- message_greet / message_farewell / message_walkaway passam a ser as falas da lista;
- se o script do NPC define a saudacao no Lua (setMessage MESSAGE_GREET), essa linha e
  comentada para valer a fala do XML.
Pode rodar de novo sem problema: NPCs ja renomeados sao pulados.
"""
import json
import os
import re
from xml.sax.saxutils import quoteattr

LISTA = 'tools/npcs_folgaot.json'


def trocar_param(xml, chave, valor):
	novo = '<parameter key="%s" value=%s />' % (chave, quoteattr(valor))
	padrao = re.compile(r'<parameter\s+key="%s"\s+value="[^"]*"\s*/>' % re.escape(chave), re.I)
	if padrao.search(xml):
		return padrao.sub(lambda m: novo, xml, count=1)
	if '<parameters>' in xml:
		return xml.replace('<parameters>', '<parameters>\n\t\t' + novo, 1)
	return xml.replace('</npc>', '\t<parameters>\n\t\t%s\n\t</parameters>\n</npc>' % novo, 1)


def main():
	lista = json.load(open(LISTA, encoding='utf-8'))
	for antigo, cfg in lista.items():
		if antigo.startswith('_'):
			continue
		novo = cfg['nome']
		orig = 'data/npc/%s.xml' % antigo
		dest = 'data/npc/%s.xml' % novo
		if not os.path.exists(orig):
			print('pulado (ja renomeado ou nao existe): %s' % antigo)
			continue
		xml = open(orig, encoding='latin-1').read()
		xml = re.sub(r'(<npc\s+name=)"[^"]*"', lambda m: m.group(1) + quoteattr(novo), xml, count=1)
		if cfg.get('greet'):
			xml = trocar_param(xml, 'message_greet', cfg['greet'])
		if cfg.get('farewell'):
			xml = trocar_param(xml, 'message_farewell', cfg['farewell'])
			xml = trocar_param(xml, 'message_walkaway', cfg['farewell'])
		open(dest, 'w', encoding='latin-1').write(xml)
		if os.path.abspath(dest) != os.path.abspath(orig):
			os.remove(orig)
		m = re.search(r'script="([^"]+)"', xml)
		if m and cfg.get('greet'):
			scr = 'data/npc/scripts/' + m.group(1)
			if os.path.exists(scr):
				s = open(scr, encoding='latin-1').read()
				s2 = re.sub(r'^(\s*)(npcHandler:setMessage\(MESSAGE_GREET,.*)$', r'\1-- FolgaOt: saudacao no XML. \2', s, flags=re.M)
				if s2 != s:
					open(scr, 'w', encoding='latin-1').write(s2)
		print('%s -> %s' % (antigo, novo))


if __name__ == '__main__':
	main()
