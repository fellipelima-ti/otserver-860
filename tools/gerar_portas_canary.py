#!/usr/bin/env python3
"""
FolgaOt - portas do Tibia atual (mapa do Canary) que o nosso script de portas nao conhecia.

Uso (na pasta do servidor):  python3 tools/gerar_portas_canary.py <pasta do canary>

Le data/libs/tables/doors.lua do Canary (KeyDoorTable, CustomDoorTable, QuestDoorTable, LevelDoorTable; ids do cliente),
traduz para os ids do nosso servidor e grava data/lib/core/helblazer_portas_canary.lua (PORTAS_CANARY) so com as portas
que nao estao nas listas do data/global.lua. Usado por data/scripts/actions/others/doors.lua e
data/scripts/movements/portas_canary.lua.
"""
import re
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402

SAIDA = 'data/lib/core/helblazer_portas_canary.lua'


def main():
	canary = sys.argv[1]
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	t = open(canary + '/data/libs/tables/doors.lua').read()
	g = open('data/global.lua', encoding='latin-1').read()
	nossos = set(int(x) for x in re.findall(r'\b(\d{3,6})\b', g[g.index('keys = {'):g.index('function getDistanceBetween')]))
	m = {k: {} for k in ('abrir', 'fechar', 'trancada', 'trancar', 'quest', 'questAberta', 'nivel', 'nivelAberta')}
	for nome in ('KeyDoorTable', 'CustomDoorTable', 'QuestDoorTable', 'LevelDoorTable'):
		bloco = t[t.index(nome + ' = {'):]
		bloco = bloco[:bloco.index('\n}')]
		for e in re.finditer(r'\{([^{}]*)\}', bloco):
			d = {k: c2s.get(int(v)) for k, v in re.findall(r'(\w+)\s*=\s*(\d+)', e.group(1))}
			if not all(d.values()) or set(d.values()) <= nossos:
				continue
			fechada, aberta = d.get('closedDoor'), d.get('openDoor')
			if nome == 'QuestDoorTable':
				m['quest'][fechada], m['questAberta'][aberta] = aberta, fechada
			elif nome == 'LevelDoorTable':
				m['nivel'][fechada], m['nivelAberta'][aberta] = aberta, fechada
			else:
				m['abrir'][fechada], m['fechar'][aberta] = aberta, fechada
				if d.get('lockedDoor'):
					m['trancada'][d['lockedDoor']] = fechada
					m['trancar'][fechada] = d['lockedDoor']
	with open(SAIDA, 'w') as f:
		f.write('-- FolgaOt: portas do Tibia atual (gerado por tools/gerar_portas_canary.py a partir do doors.lua do Canary)\n')
		f.write('-- abrir/fechar: comuns e de chave; trancada (porta trancada -> fechada) e trancar (fechada -> trancada) para chaves;\n')
		f.write('-- quest e nivel: fechada -> aberta (e questAberta/nivelAberta: aberta -> fechada, para fechar ao sair)\n')
		f.write('PORTAS_CANARY = {\n')
		for k, v in m.items():
			f.write('\t%s = {%s},\n' % (k, ', '.join('[%d] = %d' % (a, b) for a, b in sorted((x, y) for x, y in v.items() if x and y))))
		f.write('}\n')
	print(' '.join('%s=%d' % (k, len(v)) for k, v in m.items()))


if __name__ == '__main__':
	main()
