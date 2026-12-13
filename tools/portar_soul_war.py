#!/usr/bin/env python3
"""
FolgaOt - porta a quest Soul War do Canary (opentibiabr).

Uso (na pasta do servidor, depois de tools/importar_mare_soul_war.py):
  python3 tools/portar_soul_war.py <pasta do canary>

Gera:
  data/scripts/lib/quests_soulwar.lua          lib da quest (SoulWarQuest, taints, alavancas...) + ajustes FolgaOt
  data/scripts/quests_canary/soul_war/*.lua    scripts da quest e as magias de monstro que os monstros dela usam
Trocas:
  - ids de item do cliente (Canary) para os do nosso servidor, so onde o script usa id de item
    (nunca em Position(...) nem em x = / y = / z =);
  - Action:position(p) vira QC.pos_A (a nossa Action nao tem position);
  - eventos de criatura que o Canary poe no arquivo do monstro (monster.events) vao para a tabela SoulWarEventos,
    registrada quando o monstro nasce ou troca de tipo;
  - AJUSTES: correcoes de coisas que nao existem aqui ou que estao quebradas no proprio Canary.
A biblioteca de compatibilidade (KV, Zone, Encounter, EventCallback por nome...) fica em data/scripts/lib/extra_canary.lua.
"""
import glob
import os
import re
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from canary_comum import dano_positivo  # noqa: E402

LIB = 'data/scripts/lib/quests_soulwar.lua'
SAIDA = 'data/scripts/quests_canary/soul_war'
# magias de monstro do Canary que os monstros da Soul War usam e que funcionam aqui como estao; as outras (correntes,
# root, fear) usam recursos que o nosso TFS nao tem e foram reescritas em soul_war/folgaot_magias.lua
MAGIAS = ['destroy_magic_walls', 'dread_intruder_wave', 'single_cloud_chain']
CAB = '-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_soul_war.py\n'

AJUSTES = {
	'lib': [
		# o Canary le um campo que nao existe (necromanticRemainsId): o item e o necromanticRemainsItemId
		('SoulWarQuest.necromanticRemainsId', 'SoulWarQuest.necromanticRemainsItemId'),
		# Monk's Apparition: o nosso cliente nao tem a aparencia (o monstro nao existe aqui)
		('\t\t"Sorcerer\'s Apparition",\n\t\t"Monk\'s Apparition",\n', '\t\t"Sorcerer\'s Apparition",\n'),
	],
	'soul_war_mechanics.lua': [
		# erro de digitacao do Canary
		('SoulWarQuest.ebbAndFlowmapsPath.ebbFlow', 'SoulWarQuest.ebbAndFlow.mapsPath.ebbFlow'),
		# fourthTaintBossesDeath:register() aparece duas vezes
		('bossesDeath:register()\n\nfourthTaintBossesDeath:register()', 'bossesDeath:register()'),
	],
	'globalevent-ebb_and_flow_change_maps.lua': [
		# GlobalEvent.onSave nao existe no nosso TFS: limpa ao desligar
		('function cleanupOnSave.onSave()', 'function cleanupOnSave.onShutdown()'),
	],
}


def converter_ids(s, conv):
	def lista(m):
		return re.sub(r'\d+', lambda n: str(conv(int(n.group(0)))), m.group(0))

	# campos de id de item: fooId = 123 / fooIds = { 1, 2 } / boatId, doorId...
	s = re.sub(r'\b\w*Id\s*=\s*\d+', lista, s)
	s = re.sub(r'\b\w*Ids\s*=\s*\{[\d,\s]+\}', lista, s)
	# chamadas que recebem id de item
	for ctx in (r':id\(\s*[\d,\s]+\)', r'getItemById\(\s*\d+', r'transform\(\s*\d+', r'Game\.createItem\(\s*\d+',
			r'getId\(\)\s*[=~]=\s*\d+', r'addItem\(\s*\d+', r'removeItem\(\s*\d+', r'\bid\s*=\s*\d+\s*,\s*name\s*='):
		s = re.sub(ctx, lista, s)
	# tabelas com id de item na chave: poolDamagePercentages, rottenWastelandShrines
	s = re.sub(r'\[\d{5}\]\s*=\s*(?=0\.\d|\{\s*x\s*=)', lista, s)
	# (a lista tileItemIds = { ... } ja entra na regra de "fooIds = { }" acima)
	return s


def portar(s, conv, chave):
	s = converter_ids(s, conv)
	s = dano_positivo(s)
	acoes = set(re.findall(r'local\s+(\w+)\s*=\s*Action\(\)', s))
	s = re.sub(r'\b(\w+):position\(', lambda m: 'QC.pos_A(%s, ' % m.group(1) if m.group(1) in acoes else m.group(0), s)
	for velho, novo in AJUSTES.get(chave, []):
		if velho not in s:
			print('AJUSTE NAO APLICADO em %s: %s' % (chave, velho[:60]))
		s = s.replace(velho, novo)
	return s


def eventos_monstros(base):
	"""{tipo do monstro em minusculas: [eventos]} dos monstros do Canary que usam eventos da Soul War."""
	nomes_sw = set()
	for f in glob.glob(base + '/scripts/quests/soul_war/*.lua') + [base + '/lib/quests/soul_war.lua']:
		nomes_sw |= set(re.findall(r'CreatureEvent\("([^"]+)"\)', open(f, encoding='utf-8').read()))
	out = {}
	for f in glob.glob(base + '/monster/**/*.lua', recursive=True):
		t = open(f, encoding='utf-8', errors='replace').read()
		m = re.search(r'createMonsterType\("([^"]+)"', t)
		ev = re.search(r'monster\.events\s*=\s*\{([^}]*)\}', t)
		if not m or not ev:
			continue
		evs = [e for e in re.findall(r'"([^"]+)"', ev.group(1)) if e in nomes_sw]
		if evs:
			out[m.group(1).lower()] = evs
	return out


def main():
	canary = sys.argv[1]
	base = canary + '/data-otservbr-global'
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	sem = set()

	def conv(n):
		s = c2s.get(n)
		if s is None:
			sem.add(n)
			return n
		return s

	os.makedirs(SAIDA, exist_ok=True)
	for f in glob.glob(SAIDA + '/*.lua'):
		if not os.path.basename(f).startswith('folgaot_'):  # os folgaot_* sao feitos a mao
			os.remove(f)
	s = portar(open(base + '/lib/quests/soul_war.lua', encoding='utf-8').read(), conv, 'lib')
	evs = eventos_monstros(base)
	tab = ''.join('\t[%s] = {%s},\n' % (lua_str(k), ', '.join(lua_str(e) for e in v)) for k, v in sorted(evs.items()))
	extra = open(__file__.rsplit('/', 1)[0] + '/soul_war_folgaot.lua', encoding='utf-8').read()
	open(LIB, 'w', encoding='utf-8').write(CAB + s + '\n-- eventos que o Canary poe no arquivo de cada monstro (monster.events)\nSoulWarEventos = {\n' + tab + '}\n\n' + extra)
	print('lib -> %s (%d tipos de monstro com eventos)' % (LIB, len(evs)))
	n = 0
	for f in sorted(glob.glob(base + '/scripts/quests/soul_war/*.lua')):
		nome = os.path.basename(f)
		s = portar(open(f, encoding='utf-8').read(), conv, nome)
		open(os.path.join(SAIDA, nome.replace('-', '_')), 'w', encoding='utf-8').write(CAB + s)
		n += 1
	for m in MAGIAS:
		s = portar(open(base + '/scripts/spells/monster/%s.lua' % m, encoding='utf-8').read(), conv, m + '.lua')
		open(os.path.join(SAIDA, 'magia_' + m + '.lua'), 'w', encoding='utf-8').write(CAB + s)
		n += 1
	print('scripts -> %s (%d arquivos)' % (SAIDA, n))
	if sem:
		print('ids sem item no nosso servidor (ficaram iguais, conferir): %s' % sorted(sem))


def lua_str(s):
	return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


if __name__ == '__main__':
	main()
