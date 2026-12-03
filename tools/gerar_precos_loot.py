#!/usr/bin/env python3
"""
FolgaOt - gera a tabela de precos do NPC de venda de loot (data/lib/core/helblazer_precos_loot.lua).

Uso (na pasta do servidor):  python3 tools/gerar_precos_loot.py [pasta do canary]
Preco de cada item = o maior valor que algum NPC paga por ele: os NPCs do FolgaOt (data/npc, shop_sellable e
addSellableItem) e, se der a pasta do Canary, os NPCs dele (data-otservbr-global/npc, "sell = ..."; o id ali e o do
cliente). So entram itens que algum monstro dropa (site/bestiario/dados.js e os loots dos monstros).
"""
import glob
import json
import re
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402

SAIDA = 'data/lib/core/helblazer_precos_loot.lua'
NAO_VENDE = {2148, 2152, 2160}  # moedas


def main():
	precos = {}

	def guardar(i, v):
		if v > 0 and i not in NAO_VENDE:
			precos[i] = max(precos.get(i, 0), v)

	for f in glob.glob('data/npc/*.xml'):
		t = open(f, encoding='latin-1').read()
		for m in re.finditer(r'key="shop_sellable" value="([^"]*)"', t):
			for e in m.group(1).split(';'):
				p = [x.strip() for x in e.split(',')]
				if len(p) >= 3 and p[-2].isdigit() and p[-1].isdigit():
					guardar(int(p[-2]), int(p[-1]))
	for f in glob.glob('data/npc/scripts/**/*.lua', recursive=True):
		t = open(f, encoding='latin-1').read()
		for m in re.finditer(r'addSellableItem\(\{[^}]*\},\s*(\d+),\s*(\d+)', t):
			guardar(int(m.group(1)), int(m.group(2)))
	nossos = len(precos)

	if len(sys.argv) > 1:
		_, _, cliente_servidor, _ = ler_otb('data/items/items.otb')
		for f in glob.glob(sys.argv[1] + '/data-otservbr-global/npc/*.lua'):
			t = open(f, encoding='latin-1').read()
			for m in re.finditer(r'clientId\s*=\s*(\d+)\s*,\s*sell\s*=\s*(\d+)', t):
				sid = cliente_servidor.get(int(m.group(1)))
				if sid:
					guardar(sid, int(m.group(2)))

	# so o que monstros dropam
	loot = set()
	for f in glob.glob('data/monster/**/*.xml', recursive=True):
		loot |= {int(x) for x in re.findall(r'<item [^>]*\bid="(\d+)"', open(f, encoding='latin-1').read())}
	for f in glob.glob('data/scripts/monsters/**/*.lua', recursive=True):
		loot |= {int(x) for x in re.findall(r'\bid\s*=\s*(\d+)', open(f, encoding='latin-1').read())}
	nomes = {}
	x = open('data/items/items.xml', encoding='latin-1').read()
	for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*?name="([^"]*)"', x):
		a = int(m.group(1) or m.group(2))
		b = int(m.group(1) or m.group(3))
		for i in range(a, b + 1):
			nomes.setdefault(i, m.group(4))
	por_nome = {}
	for i, n in nomes.items():
		por_nome.setdefault(n.lower(), []).append(i)
	try:
		d = json.loads(open('site/bestiario/dados.js', encoding='utf-8').read().split('=', 1)[1].rstrip().rstrip(';'))
		for mon in d:
			for item in mon['l']:
				loot |= set(por_nome.get(item[0].lower(), []))
	except (OSError, ValueError):
		pass

	tabela = {i: v for i, v in precos.items() if i in loot}
	with open(SAIDA, 'w', encoding='latin-1') as f:
		f.write('-- FolgaOt: precos do NPC de venda de loot (gerado por tools/gerar_precos_loot.py; nao edite a mao)\n')
		f.write('-- [id do item] = gold que o NPC paga por unidade\n')
		f.write('HELBLAZER_PRECOS_LOOT = {\n')
		for i in sorted(tabela):
			f.write('\t[%d] = %d, -- %s\n' % (i, tabela[i], nomes.get(i, '?').replace('\n', ' ')))
		f.write('}\n')
	print('%d itens de loot com preco (%d precos dos NPCs do FolgaOt, %d no total)' % (len(tabela), nossos, len(precos)))


if __name__ == '__main__':
	main()
