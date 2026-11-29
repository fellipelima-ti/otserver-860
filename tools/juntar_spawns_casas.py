#!/usr/bin/env python3
"""
FolgaOt - junta os arquivos de spawns e casas do mapa global aos nossos
(par do tools/juntar_mapas.py, com os mesmos offsets).

Uso:
  python3 tools/juntar_spawns_casas.py NOSSO-spawn.xml GLOBAL-spawn.xml NOSSO-house.xml GLOBAL-house.xml PASTA_SAIDA \
      --casa-offset 10000 --cidade-offset 5 --pular-cidades 14,19,20,21 [--sem-npcs]

- Spawns de monstros que o servidor nao conhece sao descartados (lista no fim).
  Alguns nomes antigos sao traduzidos (ex.: Beholder -> Bonelord).
- NPCs do mapa global entram so se existir data/npc/<nome>.xml.
"""
import argparse
import glob
import os
import re
import xml.etree.ElementTree as ET
from xml.sax.saxutils import quoteattr

ALIAS = {
	'beholder': 'Bonelord',
	'elder beholder': 'Elder Bonelord',
	'lava hole': 'Lavahole',
	'demon (goblin)': 'Goblin',
}


def monstros_conhecidos():
	nomes = {}
	xml = open('data/monster/monsters.xml', encoding='latin-1').read()
	for n in re.findall(r'name="([^"]+)"', xml):
		nomes[n.lower()] = n
	for f in glob.glob('data/scripts/monsters/**/*.lua', recursive=True):
		m = re.search(r'createMonsterType\("([^"]+)"', open(f, errors='ignore').read())
		if m:
			nomes[m.group(1).lower()] = m.group(1)
	return nomes


def npcs_conhecidos():
	return {os.path.splitext(x)[0].lower() for x in os.listdir('data/npc') if x.endswith('.xml')}


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument('spawn_nosso')
	ap.add_argument('spawn_global')
	ap.add_argument('casa_nossa')
	ap.add_argument('casa_global')
	ap.add_argument('saida')
	ap.add_argument('--casa-offset', type=int, default=10000)
	ap.add_argument('--cidade-offset', type=int, default=5)
	ap.add_argument('--pular-cidades', default='')
	ap.add_argument('--cidade-padrao', type=int, default=7, help='cidade (nova numeracao) para casas de cidades puladas')
	ap.add_argument('--extras', default='', help='XML com spawns extras (ex.: tools/spawns_extras.xml)')
	ap.add_argument('--log-servidor', default='', help='log do servidor: tira monstros das posicoes onde "Couldn\'t spawn"')
	a = ap.parse_args()
	pular = {int(x) for x in a.pular_cidades.split(',') if x.strip()}

	mons = monstros_conhecidos()
	# Marinheiros dos extras substituem os NPCs de viagem originais a ate 3 pisos deles
	marinheiros = []
	viajantes = set()
	if a.extras:
		for sp in ET.parse(a.extras).getroot().iter('spawn'):
			for c in sp:
				if c.tag == 'npc' and c.get('name') == 'Marinheiro Folga':
					marinheiros.append((int(sp.get('centerx')), int(sp.get('centery')), int(sp.get('centerz'))))
		for f in glob.glob('data/npc/*.xml'):
			x = open(f, encoding='latin-1').read()
			m = re.search(r'script="([^"]+)"', x)
			if m and os.path.exists('data/npc/scripts/' + m.group(1)) and 'StdModule.travel' in open('data/npc/scripts/' + m.group(1), encoding='latin-1').read():
				viajantes.add(re.search(r'name="([^"]+)"', x).group(1).lower())
	n_subst = 0
	bloqueadas = set()
	if a.log_servidor and os.path.exists(a.log_servidor):
		for m in re.finditer(r"Couldn't spawn monster \"[^\"]+\" on position: \( *(\d+) */ *(\d+) */ *(\d+) *\)", open(a.log_servidor, errors='ignore').read()):
			bloqueadas.add(tuple(int(x) for x in m.groups()))
	n_bloq = 0
	npcs = npcs_conhecidos()
	# NPCs renomeados pelo FolgaOt (tools/npcs_folgaot.json)
	renomes = {}
	if os.path.exists('tools/npcs_folgaot.json'):
		import json
		for antigo, cfg in json.load(open('tools/npcs_folgaot.json', encoding='utf-8')).items():
			if not antigo.startswith('_'):
				renomes[antigo.lower()] = cfg['nome']

	# ---------- spawns ----------
	nosso = open(a.spawn_nosso, encoding='latin-1').read()
	glob_xml = open(a.spawn_global, encoding='latin-1').read()
	descartados = {}
	npc_fora = {}
	blocos = []
	n_mons = n_npcs = 0
	raiz = ET.fromstring(glob_xml.encode('latin-1'))
	for sp in raiz.iter('spawn'):
		linhas = []
		for c in sp:
			if c.tag not in ('monster', 'npc'):
				continue
			nome = c.get('name', '')
			# tempo de renascimento minimo do servidor: 10 s
			# o servidor aceita de 10 s a 1 dia; valores fora disso (ha lixo no mapa global) viram 60 s
			try:
				st = int(c.get('spawntime', '60'))
			except ValueError:
				st = 60
			c.set('spawntime', str(10 if 0 < st < 10 else (st if 10 <= st <= 86400 else 60)))
			if c.tag == 'monster':
				pos = (int(sp.get('centerx')) + int(c.get('x', 0)), int(sp.get('centery')) + int(c.get('y', 0)), int(sp.get('centerz')))
				if pos in bloqueadas:
					n_bloq += 1
					continue
				real = ALIAS.get(nome.lower()) or mons.get(nome.lower())
				if not real:
					descartados[nome] = descartados.get(nome, 0) + 1
					continue
				c.set('name', real)
				n_mons += 1
			else:
				if nome.lower() in renomes:
					nome = renomes[nome.lower()]
					c.set('name', nome)
				pos = (int(sp.get('centerx')) + int(c.get('x', 0)), int(sp.get('centery')) + int(c.get('y', 0)), int(sp.get('centerz')))
				if nome.lower() in viajantes and any(m[2] == pos[2] and abs(m[0] - pos[0]) <= 3 and abs(m[1] - pos[1]) <= 3 for m in marinheiros):
					n_subst += 1
					continue
				if nome.lower() not in npcs:
					npc_fora[nome] = 1
					continue
				n_npcs += 1
			at = ' '.join('%s=%s' % (k, quoteattr(v)) for k, v in c.attrib.items())
			linhas.append('\t\t<%s %s />' % (c.tag, at))
		if linhas:
			if int(sp.get('radius', '0')) > 30:
				sp.set('radius', '30')
			at = ' '.join('%s=%s' % (k, quoteattr(v)) for k, v in sp.attrib.items())
			blocos.append('\t<spawn %s>\n%s\n\t</spawn>' % (at, '\n'.join(linhas)))
	if a.extras:
		ex = open(a.extras, encoding='utf-8').read()
		corpo = ex[ex.index('<spawns>') + len('<spawns>'):ex.rindex('</spawns>')]
		blocos.append('\t<!-- ===== Extras (' + os.path.basename(a.extras) + ') ===== -->' + corpo.rstrip())
	# nos nossos spawns tambem: tira monstros das posicoes recusadas pelo servidor
	if bloqueadas:
		def _limpa(m):
			cx, cy, cz = int(m.group(1)), int(m.group(2)), int(m.group(3))
			corpo = m.group(5)
			def _mon(mm):
				x = int(re.search(r'x="(-?\d+)"', mm.group(0)).group(1))
				y = int(re.search(r'y="(-?\d+)"', mm.group(0)).group(1))
				return '' if (cx + x, cy + y, cz) in bloqueadas else mm.group(0)
			corpo = re.sub(r'[ \t]*<monster [^>]*/>\n?', _mon, corpo)
			if '<monster' not in corpo and '<npc' not in corpo:
				return ''  # spawn ficou vazio
			return m.group(0).replace(m.group(5), corpo)
		nosso = re.sub(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"([^>]*)>(.*?)</spawn>', _limpa, nosso, flags=re.S)
	fim = nosso.rfind('</spawns>')
	saida_spawn = nosso[:fim].rstrip() + '\n\t<!-- ===== Mapa global (otservme/global860) ===== -->\n' + '\n'.join(blocos) + '\n</spawns>\n'
	open(os.path.join(a.saida, 'forgotten-spawn.xml'), 'w', encoding='latin-1').write(saida_spawn)

	# ---------- casas ----------
	casa_nossa = open(a.casa_nossa, encoding='latin-1').read()
	casa_glob = open(a.casa_global, encoding='latin-1').read()
	novas = []
	for m in re.finditer(r'<house ([^>]*?)/>', casa_glob):
		at = m.group(1)
		if re.search(r'entryx="0"', at) or not re.search(r'entryx="\d+"', at):
			continue
		hid = int(re.search(r'houseid="(\d+)"', at).group(1)) + a.casa_offset
		tid = int(re.search(r'townid="(\d+)"', at).group(1))
		tid = a.cidade_padrao if tid in pular else tid + a.cidade_offset
		at = re.sub(r'houseid="\d+"', 'houseid="%d"' % hid, at)
		at = re.sub(r'townid="\d+"', 'townid="%d"' % tid, at)
		novas.append('\t<house %s />' % at.strip())
	fim = casa_nossa.rfind('</houses>')
	saida_casa = casa_nossa[:fim].rstrip() + '\n' + '\n'.join(novas) + '\n</houses>\n'
	open(os.path.join(a.saida, 'forgotten-house.xml'), 'w', encoding='latin-1').write(saida_casa)

	print('spawns globais: %d blocos, %d monstros, %d npcs' % (len(blocos), n_mons, n_npcs))
	print('casas globais: %d' % len(novas))
	print('monstros tirados de posicoes bloqueadas: %d' % n_bloq)
	print('npcs de viagem substituidos pelo Marinheiro Folga: %d' % n_subst)
	print('monstros descartados (%d tipos, %d spawns):' % (len(descartados), sum(descartados.values())))
	for n, q in sorted(descartados.items(), key=lambda x: -x[1]):
		print('   %4d %s' % (q, n))
	print('npcs sem arquivo em data/npc: %d' % len(npc_fora))


if __name__ == '__main__':
	main()
