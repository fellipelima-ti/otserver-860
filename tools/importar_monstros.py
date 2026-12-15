#!/usr/bin/env python3
"""
FolgaOt - traz monstros do Canary (opentibiabr) e os spawns deles nas cidades importadas.

Uso (na pasta do servidor, depois de tools/estender_itens.py e tools/cidades_canary.sh):
  python3 tools/importar_monstros.py <pasta do canary> <Tibia.dat do cliente ou pasta data/things/1525> --area x0 y0 x1 y1 [--area ...]
  python3 tools/importar_monstros.py <pasta do canary> <Tibia.dat do cliente> --monstro "Sphinx" [--monstro ...]

- Para cada monstro que aparece nos spawns do Canary dentro das areas:
    * se ja temos um monstro com esse nome, usa o nosso;
    * senao converte o arquivo do Canary para data/scripts/monsters/canary/<nome>.lua
      (loot e corpo com os ids do nosso servidor; tira os scripts que so existem no Canary).
      Monstro cuja aparencia o nosso cliente nao tem fica de fora.
- Os spawns vao para o forgotten-spawn.xml entre os marcadores "MONSTROS CANARY".
O jeito de escrever ataque do Canary (condition, speedChange, summon...) e aceito pelo
data/scripts/lib/register_monster_type.lua.
"""
import argparse
import os
import re
import struct
import sys
import xml.etree.ElementTree as ET
from collections import Counter

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402

SAIDA = 'data/scripts/monsters/canary'
SPAWN = 'data/world/forgotten-spawn.xml'
# corpo do 8.60 por raca (behemoth, giant spider, lich, demon, energy elemental)
# aparencias que existem no Tibia.dat mas estao em branco no Tibia.spr do nosso cliente: trocadas por uma parecida
APARENCIA_SUBSTITUTA = {}  # com os graficos do Tibia 15 o cliente desenha todas as aparencias do Canary
# monstro que e um objeto (lookTypeEx) com item que o nosso cliente nao desenha: id do NOSSO servidor no lugar
ITEM_SUBSTITUTO = {'Alchemist Container': 5513}  # distilling machine
CORPO_PADRAO = {'blood': 5999, 'venom': 5977, 'undead': 6028, 'fire': 5995, 'energy': 8966}


def nossos_monstros():
	nomes = set()
	for base in ('data/scripts/monsters', 'data/monster'):
		for raiz, _, arquivos in os.walk(base):
			if raiz.startswith(SAIDA):
				continue
			for f in arquivos:
				t = open(os.path.join(raiz, f), encoding='latin-1').read()
				if f.endswith('.lua'):
					nomes |= {m.lower() for m in re.findall(r'createMonsterType\("([^"]+)"', t)}
				elif f.endswith('.xml'):
					m = re.search(r'<monster name="([^"]+)"', t)
					if m:
						nomes.add(m.group(1).lower())
	return nomes


def nomes_de_itens():
	nomes = set()
	for el in ET.parse('data/items/items.xml').getroot().iter('item'):
		if el.get('name'):
			nomes.add(el.get('name').lower())
	return nomes


def tirar_funcoes(t):
	"""tira mType.onX = function ... end e monster.events = {...}."""
	linhas, out, i = t.split('\n'), [], 0
	while i < len(linhas):
		ln = linhas[i]
		if re.match(r'^mType\.\w+\s*=\s*function', ln):
			if not re.search(r'\bend\s*$', ln):
				i += 1
				while i < len(linhas) and linhas[i].rstrip() != 'end':
					i += 1
			i += 1
			continue
		if re.match(r'^monster\.events\s*=\s*\{', ln):
			while i < len(linhas) and not linhas[i].rstrip().endswith('}'):
				i += 1
			i += 1
			continue
		if re.match(r'^[A-Z]\w*\(', ln):
			# funcao que so existe no Canary (ex.: RegisterPrimalPackBeast)
			i += 1
			continue
		out.append(ln)
		i += 1
	return '\n'.join(out)


class Conversor:
	def __init__(self, canary, dat_max_outfit):
		_, _, self.mapa, _ = ler_otb('data/items/items.otb')
		self.itens = nomes_de_itens()
		self.max_outfit = dat_max_outfit
		self.canary_nome_id = {}
		for el in ET.parse(canary + '/data/items/items.xml').getroot().iter('item'):
			if el.get('id') and el.get('name'):
				self.canary_nome_id.setdefault(el.get('name').lower(), int(el.get('id')))
		self.st = Counter()

	def item(self, cid):
		return self.mapa.get(cid)

	def loot(self, ln):
		m = re.search(r'\bid\s*=\s*(\d+)', ln)
		if m:
			sid = self.item(int(m.group(1)))
			if not sid:
				self.st['loot sem item no cliente (tirado)'] += 1
				return None
			return ln[:m.start()] + 'id = %d' % sid + ln[m.end():]
		m = re.search(r'\bname\s*=\s*"([^"]+)"', ln)
		if m:
			nome = m.group(1).lower()
			if nome in self.itens:
				return ln[:m.start()] + 'id = "%s"' % m.group(1) + ln[m.end():]
			cid = self.canary_nome_id.get(nome)
			sid = cid and self.item(cid)
			if sid:
				return ln[:m.start()] + 'id = %d' % sid + ln[m.end():]
			self.st['loot sem item no cliente (tirado)'] += 1
			return None
		return ln

	def converter(self, texto, nome):
		# aparencia substituta antes da checagem (o original pode nem existir no nosso cliente)
		n = re.search(r'createMonsterType\("([^"]+)"', texto)
		if n and n.group(1) in APARENCIA_SUBSTITUTA:
			texto = re.sub(r'lookType\s*=\s*\d+', 'lookType = %d' % APARENCIA_SUBSTITUTA[n.group(1)], texto, count=1)
		if n and n.group(1) in ITEM_SUBSTITUTO:
			texto = re.sub(r'lookTypeEx\s*=\s*\d+', 'lookTypeEx = %d' % ITEM_SUBSTITUTO[n.group(1)], texto, count=1)
		m = re.search(r'lookType\s*=\s*(\d+)', texto)
		if m and int(m.group(1)) > self.max_outfit:
			return None
		m = re.search(r'lookTypeEx\s*=\s*(\d+)', texto)
		if m and int(m.group(1)) and not (n and n.group(1) in ITEM_SUBSTITUTO):
			sid = self.item(int(m.group(1)))
			if not sid:
				return None
			texto = texto[:m.start()] + 'lookTypeEx = %d' % sid + texto[m.end():]
		texto = tirar_funcoes(texto)
		nome = re.search(r'createMonsterType\("([^"]+)"', texto)
		if nome and nome.group(1) in APARENCIA_SUBSTITUTA:
			texto = re.sub(r'lookType\s*=\s*\d+', 'lookType = %d' % APARENCIA_SUBSTITUTA[nome.group(1)], texto, count=1)
		# racas que o nosso servidor conhece
		texto = re.sub(r'monster\.race\s*=\s*"(?!venom"|blood"|undead"|fire"|energy")[^"]*"', 'monster.race = "blood"', texto)
		m = re.search(r'monster\.corpse\s*=\s*(\d+)', texto)
		if m:
			sid = self.item(int(m.group(1))) if int(m.group(1)) else 0
			# corpo 0 no Canary: a criatura some sem corpo (cavalos, pilares, ovos...); so poe corpo padrao se tiver loot
			tem_loot = re.search(r'monster\.loot\s*=\s*\{\s*\{', texto)
			if not sid and not int(m.group(1)) and not tem_loot:
				sid = 0
			elif not sid:
				# corpo que o nosso cliente nao desenha: um do 8.60 da mesma raca (sem corpo nao tem loot)
				raca = re.search(r'monster\.race\s*=\s*"(\w+)"', texto)
				sid = CORPO_PADRAO.get(raca.group(1) if raca else 'blood', CORPO_PADRAO['blood'])
			texto = texto[:m.start()] + 'monster.corpse = %d' % sid + texto[m.end():]
		out, no_loot, prof = [], False, 0
		for ln in texto.split('\n'):
			if re.match(r'^monster\.loot\s*=\s*\{', ln):
				no_loot = not ln.rstrip().endswith('}')
				out.append(ln)
				continue
			if no_loot:
				if ln.rstrip() == '}':
					no_loot = False
				else:
					ln = self.loot(ln)
					if ln is None:
						continue
			out.append(ln)
		cab = '-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py\n'
		return cab + '\n'.join(out)


def achar_arquivos(canary):
	arq = {}
	for base in (canary + '/data-otservbr-global/monster', canary + '/data/monster'):
		for raiz, _, fs in os.walk(base):
			for f in fs:
				if f.endswith('.lua'):
					t = open(os.path.join(raiz, f), encoding='utf-8', errors='replace').read()
					m = re.search(r'createMonsterType\("([^"]+)"', t)
					if m:
						arq.setdefault(m.group(1).lower(), (m.group(1), t))
	return arq


def max_roupa(dat):
	"""maior roupa que o cliente desenha: Tibia.dat (8.60) ou a pasta dos graficos do Tibia 15 (appearances-*.dat)"""
	if os.path.isdir(dat):
		import glob
		from ajustar_appearances import campos
		arq = [x for x in glob.glob(os.path.join(dat, 'appearances-*.dat')) if not x.endswith('.lzma')][0]
		maior = 0
		for f, t, v, raw in campos(open(arq, 'rb').read()):
			if f == 2:
				maior = max(maior, next((v2 for f2, t2, v2, r2 in campos(v) if f2 == 1), 0))
		return maior
	with open(dat, 'rb') as f:
		return struct.unpack('<IHHHH', f.read(12))[2]


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument('canary')
	ap.add_argument('dat')
	ap.add_argument('--area', type=int, nargs=4, action='append', default=[])
	ap.add_argument('--fora-de', help='mapa .otbm (o nosso, antes do Canary): spawns em pisos dele ficam de fora')
	ap.add_argument('--monstro', action='append', default=[], help='converte este monstro do Canary (mesmo que ja exista um nosso)')
	ap.add_argument('--so-novos', action='store_true', help='so monstros que ainda nao existem (nem em data/scripts/monsters/canary); os outros ficam como estao')
	ap.add_argument('--bloco', default='MONSTROS CANARY', help='marcador dos spawns no forgotten-spawn.xml (outro nome = outro bloco)')
	a = ap.parse_args()
	if a.monstro:
		arquivos = achar_arquivos(a.canary)
		conv = Conversor(a.canary, max_roupa(a.dat))
		os.makedirs(SAIDA, exist_ok=True)
		for nome in a.monstro:
			original, texto = arquivos[nome.lower()]
			novo = conv.converter(texto, original)
			if novo is None:
				print('  %s: o nosso cliente nao tem a aparencia, ficou de fora' % original)
				continue
			f = re.sub(r'[^a-z0-9]+', '_', nome.lower()).strip('_') + '.lua'
			open(os.path.join(SAIDA, f), 'w', encoding='latin-1', errors='replace').write(novo)
			print('  %s -> %s/%s' % (original, SAIDA, f))
		if not a.area:
			return
	max_outfit = max_roupa(a.dat)

	spawns = []
	for sp in ET.parse(a.canary + '/data-otservbr-global/world/otservbr-monster.xml').getroot():
		cx, cy, cz = int(sp.get('centerx')), int(sp.get('centery')), int(sp.get('centerz'))
		for m in sp:
			x, y = cx + int(m.get('x')), cy + int(m.get('y'))
			z = int(m.get('z') or cz)
			if any(x0 <= x <= x1 and y0 <= y <= y1 for x0, y0, x1, y1 in a.area):
				spawns.append((m.get('name'), x, y, z, int(m.get('spawntime') or 60)))

	if a.fora_de:
		import importar_cidade as ic
		from types import SimpleNamespace
		x0 = min(s[1] for s in spawns); y0 = min(s[2] for s in spawns)
		x1 = max(s[1] for s in spawns); y1 = max(s[2] for s in spawns)
		velho = ic.MAPA
		ic.MAPA = a.fora_de
		imp = ic.Importador.__new__(ic.Importador)
		imp.x0, imp.y0, imp.x1, imp.y1 = x0, y0, x1, y1
		antigos = imp.nossos_pisos()
		ic.MAPA = velho
		antes = len(spawns)
		spawns = [s for s in spawns if (s[1], s[2], s[3]) not in antigos]
		print('spawns em pisos do nosso mapa antigo (fora): %d' % (antes - len(spawns)))
	nossos = nossos_monstros()
	if a.so_novos:
		for f in os.listdir(SAIDA):
			if f.endswith('.lua'):
				nossos |= {m.lower() for m in re.findall(r'createMonsterType\("([^"]+)"', open(os.path.join(SAIDA, f), encoding='latin-1').read())}
	arquivos = achar_arquivos(a.canary)
	conv = Conversor(a.canary, max_outfit)
	os.makedirs(SAIDA, exist_ok=True)
	feitos, sem_arquivo, sem_visual = set(), set(), set()
	for nome in sorted({s[0].lower() for s in spawns}):
		if nome in nossos:
			continue
		if nome not in arquivos:
			sem_arquivo.add(nome)
			continue
		original, texto = arquivos[nome]
		novo = conv.converter(texto, original)
		if novo is None:
			sem_visual.add(nome)
			continue
		f = re.sub(r'[^a-z0-9]+', '_', nome).strip('_') + '.lua'
		open(os.path.join(SAIDA, f), 'w', encoding='latin-1', errors='replace').write(novo)
		feitos.add(nome)

	usaveis = feitos if a.so_novos else (nossos | feitos)
	linhas, por_nome = [], Counter()
	for nome, x, y, z, t in spawns:
		if nome.lower() not in usaveis:
			continue
		por_nome[nome] += 1
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<monster name="%s" x="0" y="0" z="%d" spawntime="%d" />\n\t</spawn>' % (
			x, y, z, nome.replace('"', '&quot;'), z, t))
	s = open(SPAWN, encoding='latin-1').read()
	b = a.bloco
	s = re.sub(r'\n?\t<!-- %s INICIO -->.*?<!-- %s FIM -->' % (re.escape(b), re.escape(b)), '', s, flags=re.S)
	i = s.rfind('</spawns>')
	s = s[:i].rstrip() + '\n\t<!-- %s INICIO -->\n' % b + '\n'.join(linhas) + '\n\t<!-- %s FIM -->\n' % b + s[i:]
	open(SPAWN, 'w', encoding='latin-1').write(s)

	for k, v in sorted(conv.st.items()):
		print('  %s: %d' % (k, v))
	print('monstros novos convertidos: %d; ja tinhamos: %d; sem visual no cliente: %d; sem arquivo no Canary: %d' % (
		len(feitos), len({s[0].lower() for s in spawns} & nossos), len(sem_visual), len(sem_arquivo)))
	if sem_visual:
		print('  sem visual:', ', '.join(sorted(sem_visual)))
	if sem_arquivo:
		print('  sem arquivo:', ', '.join(sorted(sem_arquivo)))
	print('spawns: %d de %d' % (len(linhas), len(spawns)))


if __name__ == '__main__':
	main()
