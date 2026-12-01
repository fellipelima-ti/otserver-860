#!/usr/bin/env python3
"""
FolgaOt - traz uma cidade do mapa do Tibia atual (Canary / OTServBR) para o nosso mapa.

Uso (na pasta do servidor, depois de tools/estender_itens.py):
  python3 tools/importar_cidade.py <otservbr.otbm> <canary> --nome Rathleton --cidade 24 \
      --canary-cidade 20 --area 33480 31790 33760 32080 [--andares 0 15]

  <canary>         pasta do Canary (le data/items/items.xml e data-otservbr-global/world/otservbr-house.xml)
  --cidade         numero da cidade no NOSSO mapa (templo = o do Canary)
  --canary-cidade  numero dela no Canary (para as casas e o depot)
  --area           retangulo x0 y0 x1 y1 (todos os andares)

O que faz:
  - copia cada piso do retangulo que o nosso mapa ainda NAO tem (nunca apaga nada nosso);
  - troca os ids dos itens (no Canary o id e o do cliente) pelos do nosso servidor;
  - casas: numero + 20000, entram no forgotten-house.xml (entre marcadores com o nome da cidade);
  - depots ganham o numero da cidade nova; portas de casa continuam funcionando;
  - pisos cujo chao o nosso cliente nao desenha ficam de fora (areas novas demais);
  - tira os action/unique ids das quests do Canary (menos de portas), e portais que levam para fora da area;
  - cria a cidade (templo) e alarga o mapa se precisar.
Pode rodar de novo: se a cidade ja existe, nada e copiado em dobro (os pisos ja estao no mapa).
"""
import argparse
import re
import struct
import sys
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from xml.sax.saxutils import quoteattr

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from juntar_mapas import Leitor, escapar, ESC, START, END, T_MAPDATA, T_TILEAREA, T_TILE, T_ITEM, T_TOWNS, T_TOWN, T_HOUSETILE  # noqa: E402
from estender_itens import ler_otb  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
CASAS = 'data/world/forgotten-house.xml'
CASA_OFFSET = 20000

# atributos de item no .otbm: tamanho fixo (ou 'str' = u16 + texto)
TAM = {1: 'str', 4: 2, 5: 2, 6: 'str', 7: 'str', 8: 5, 10: 2, 12: 1, 14: 1, 15: 1, 16: 4, 17: 1, 18: 4, 19: 'str', 20: 4, 21: 4,
	22: 2, 23: 4, 24: 'str', 25: 'str', 26: 'str', 27: 4, 28: 4, 29: 4, 30: 4, 31: 4, 32: 4, 33: 4, 34: 1, 35: 1}
A_AID, A_UID, A_TELE, A_DEPOT, A_HOUSEDOOR, A_COUNT = 4, 5, 8, 10, 14, 15


def ler_atributos(pr, p):
	out = []
	while p < len(pr):
		a = pr[p]
		p += 1
		t = TAM.get(a)
		if t is None:
			raise ValueError('atributo de item desconhecido %d' % a)
		if t == 'str':
			ln = struct.unpack('<H', pr[p:p + 2])[0]
			out.append((a, pr[p:p + 2 + ln]))
			p += 2 + ln
		else:
			out.append((a, pr[p:p + t]))
			p += t
	return out


class Importador:
	def __init__(self, a):
		self.a = a
		self.x0, self.y0, self.x1, self.y1 = a.area
		_, _, self.mapa, _ = ler_otb('data/items/items.otb')
		self.portas = set()
		for el in ET.parse(a.canary + '/data/items/items.xml').getroot().iter('item'):
			for at in el.findall('attribute'):
				if (at.get('key') or '').lower() == 'type' and at.get('value') == 'door':
					if el.get('id'):
						self.portas.add(int(el.get('id')))
					elif el.get('fromid'):
						self.portas.update(range(int(el.get('fromid')), int(el.get('toid')) + 1))
		self.st = Counter()
		self.casas = set()
		self.aqui = None
		self.faltando = Counter()  # piso -> itens sem desenho no nosso cliente

	def dentro(self, x, y):
		return self.x0 <= x <= self.x1 and self.y0 <= y <= self.y1

	def item(self, cid, attrs, filhos):
		"""devolve bytes do no do item (ja traduzido) ou b'' se o item nao existe aqui."""
		sid = self.mapa.get(cid)
		if sid is None:
			self.st['item sem desenho no nosso cliente (tirado)'] += 1
			self.faltando[self.aqui] += 1
			return b''
		novos = []
		for at, v in attrs:
			if at == 1:
				at = 7  # descricao antiga -> a que o servidor le
			if at == A_UID:
				self.st['unique id tirado'] += 1
				continue
			if at == A_AID and cid not in self.portas:
				self.st['action id tirado'] += 1
				continue
			if at == A_TELE:
				x, y, z = struct.unpack('<HHB', v)
				if not self.dentro(x, y):
					self.st['portal para fora tirado'] += 1
					return b''
			if at == A_DEPOT:
				v = struct.pack('<H', self.a.cidade)
			novos.append(bytes([at]) + v)
		props = struct.pack('<H', sid) + b''.join(novos)
		return bytes([START, T_ITEM]) + escapar(props) + b''.join(filhos) + bytes([END])

	def ler_item(self, L):
		"""L.p no START do item: le e devolve o no traduzido."""
		d = L.d
		L.p += 2
		pr = L.props_ate_filho()
		cid = struct.unpack('<H', pr[:2])[0]
		try:
			attrs = ler_atributos(pr, 2)
		except (ValueError, struct.error):
			attrs = []  # item estranho (ex.: id 1 do Canary): fica de fora logo abaixo
			cid = 0
		filhos = []
		while d[L.p] == START:
			filhos.append(self.ler_item(L))
		assert d[L.p] == END
		L.p += 1
		return self.item(cid, attrs, filhos)

	def ler_canary(self, ocupados):
		"""devolve {(bx,by,bz): [bytes de pisos]} so com os pisos do retangulo que nao temos."""
		L = Leitor(self.a.otbm)
		d = L.d
		L.p += 2
		L.props_ate_filho()
		L.p += 2
		L.props_ate_filho()
		areas = defaultdict(list)
		while d[L.p] == START:
			if d[L.p + 1] != T_TILEAREA:
				L.pular_no_cru()
				continue
			ini = L.p
			L.p += 2
			bx, by, bz = struct.unpack('<HHB', L.ler_props(5))
			if not (bx + 255 >= self.x0 and bx <= self.x1 and by + 255 >= self.y0 and by <= self.y1) \
					or not (self.a.andares[0] <= bz <= self.a.andares[1]):
				L.p = ini
				L.pular_no_cru()
				continue
			L.props_ate_filho()
			while d[L.p] == START:
				tipo = d[L.p + 1]
				L.p += 2
				pr = L.props_ate_filho()
				x, y = bx + pr[0], by + pr[1]
				if not self.dentro(x, y) or (x, y, bz) in ocupados:
					# pula o resto do piso
					prof, p = 1, L.p
					while prof:
						b = d[p]
						if b == ESC:
							p += 2
							continue
						if b == START:
							prof += 1
						elif b == END:
							prof -= 1
						p += 1
					L.p = p
					if self.dentro(x, y):
						self.st['piso que ja temos (mantido o nosso)'] += 1
					continue
				self.aqui = (x, y, bz)
				p = 2
				cab = bytes(pr[:2])
				if tipo == T_HOUSETILE:
					casa = struct.unpack('<I', pr[2:6])[0]
					self.casas.add(casa)
					cab += struct.pack('<I', casa + CASA_OFFSET)
					p = 6
				extra, filhos = b'', []
				while p < len(pr):
					at = pr[p]
					if at == 3:
						extra += pr[p:p + 5]
						p += 5
					elif at == 9:
						cid = struct.unpack('<H', pr[p + 1:p + 3])[0]
						filhos.append(self.item(cid, [], []))
						p += 3
					else:
						raise ValueError('atributo de piso desconhecido %d em %d,%d,%d' % (at, x, y, bz))
				while d[L.p] == START:
					filhos.append(self.ler_item(L))
				assert d[L.p] == END
				L.p += 1
				if filhos and not filhos[0]:
					# o chao nao existe no nosso cliente: o piso inteiro fica de fora (sem buraco andavel)
					self.st['piso sem chao no nosso cliente (fora)'] += 1
					continue
				self.st['pisos copiados'] += 1
				areas[(bx, by, bz)].append(bytes([START, tipo]) + escapar(cab + extra) + b''.join(filhos) + bytes([END]))
			assert d[L.p] == END
			L.p += 1
		return areas

	def nossos_pisos(self):
		L = Leitor(MAPA)
		d = L.d
		L.p += 2
		L.props_ate_filho()
		L.p += 2
		L.props_ate_filho()
		ocupados = set()
		while d[L.p] == START:
			ini = L.p
			if d[L.p + 1] != T_TILEAREA:
				L.pular_no_cru()
				continue
			L.p += 2
			bx, by, bz = struct.unpack('<HHB', L.ler_props(5))
			if not (bx + 255 >= self.x0 and bx <= self.x1 and by + 255 >= self.y0 and by <= self.y1):
				L.p = ini
				L.pular_no_cru()
				continue
			L.props_ate_filho()
			while d[L.p] == START:
				ini = L.p
				L.p += 2
				ox, oy = L.ler_props(2)
				ocupados.add((bx + ox, by + oy, bz))
				L.p = ini
				L.pular_no_cru()
			L.p += 1
		return ocupados

	def gravar(self, areas, cidade):
		L = Leitor(MAPA)
		d = L.d
		out = bytearray(d[:4])
		L.p += 2
		cab = bytearray(L.props_ate_filho())
		versao, larg, alt = struct.unpack('<IHH', cab[:8])
		larg = max(larg, min(65535, (self.x1 // 256 + 2) * 256))
		alt = max(alt, min(65535, (self.y1 // 256 + 2) * 256))
		cab[4:8] = struct.pack('<HH', larg, alt)
		out += bytes([START, 0]) + escapar(bytes(cab))
		L.p += 2
		out += bytes([START, T_MAPDATA]) + escapar(L.props_ate_filho())
		for (bx, by, bz), pisos in sorted(areas.items()):
			out += bytes([START, T_TILEAREA]) + escapar(struct.pack('<HHB', bx, by, bz)) + b''.join(pisos) + bytes([END])
		while d[L.p] == START:
			if d[L.p + 1] == T_TOWNS:
				L.p += 2
				L.props_ate_filho()
				out += bytes([START, T_TOWNS])
				while d[L.p] == START:
					ini = L.p
					L.p += 2
					tid = struct.unpack('<I', L.ler_props(4))[0]
					L.p = ini
					cru = L.pular_no_cru()
					if tid != cidade[0]:
						out += cru
				nome = cidade[1].encode('latin-1')
				out += bytes([START, T_TOWN]) + escapar(struct.pack('<IH', cidade[0], len(nome)) + nome + struct.pack('<HHB', *cidade[2])) + bytes([END])
				out += bytes([END])
				L.p += 1
			else:
				out += L.pular_no_cru()
		out += d[L.p:]
		open(MAPA, 'wb').write(out)
		return larg, alt

	def templo(self):
		L = Leitor(self.a.otbm)
		d = L.d
		L.p += 2
		L.props_ate_filho()
		L.p += 2
		L.props_ate_filho()
		while d[L.p] == START:
			if d[L.p + 1] != T_TOWNS:
				L.pular_no_cru()
				continue
			L.p += 2
			L.props_ate_filho()
			while d[L.p] == START:
				L.p += 2
				pr = L.props_ate_filho()
				tid, ln = struct.unpack('<IH', pr[:6])
				if tid == self.a.canary_cidade:
					return struct.unpack('<HHB', pr[6 + ln:11 + ln])
				L.p += 1
			break
		raise SystemExit('cidade %d nao achada no mapa do Canary' % self.a.canary_cidade)

	def casas_xml(self):
		s = open(CASAS, encoding='latin-1').read()
		marca = 'CIDADE %s' % self.a.nome.upper()
		s = re.sub(r'\n?\t<!-- %s INICIO -->.*?<!-- %s FIM -->' % (marca, marca), '', s, flags=re.S)
		linhas = []
		for el in ET.parse(self.a.canary + '/data-otservbr-global/world/otservbr-house.xml').getroot().iter('house'):
			hid = int(el.get('houseid'))
			if hid not in self.casas:
				continue
			linhas.append('\t<house name=%s houseid="%d" entryx="%s" entryy="%s" entryz="%s" rent="%s" townid="%d" size="%s" />' % (
				quoteattr(el.get('name')), hid + CASA_OFFSET, el.get('entryx'), el.get('entryy'), el.get('entryz'),
				el.get('rent'), self.a.cidade, el.get('size')))
		if linhas:
			i = s.rfind('</houses>')
			s = s[:i].rstrip() + '\n\t<!-- %s INICIO -->\n' % marca + '\n'.join(linhas) + '\n\t<!-- %s FIM -->\n' % marca + s[i:]
		open(CASAS, 'w', encoding='latin-1').write(s)
		return len(linhas)


def spawns_npcs(nome, npcs):
	"""NPCs da cidade no forgotten-spawn.xml, entre marcadores com o nome dela."""
	caminho = 'data/world/forgotten-spawn.xml'
	s = open(caminho, encoding='latin-1').read()
	marca = 'CIDADE %s' % nome.upper()
	s = re.sub(r'\n?\t<!-- %s INICIO -->.*?<!-- %s FIM -->' % (marca, marca), '', s, flags=re.S)
	linhas = []
	for n in npcs:
		quem, pos = n.split('@')
		x, y, z = (int(v) for v in pos.split(','))
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<npc name=%s x="0" y="0" z="%d" spawntime="60" />\n\t</spawn>' % (
			x, y, z, quoteattr(quem), z))
	if linhas:
		i = s.rfind('</spawns>')
		s = s[:i].rstrip() + '\n\t<!-- %s INICIO -->\n' % marca + '\n'.join(linhas) + '\n\t<!-- %s FIM -->\n' % marca + s[i:]
	open(caminho, 'w', encoding='latin-1').write(s)


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument('otbm')
	ap.add_argument('canary')
	ap.add_argument('--nome', required=True)
	ap.add_argument('--cidade', type=int, required=True)
	ap.add_argument('--canary-cidade', type=int, required=True)
	ap.add_argument('--area', type=int, nargs=4, required=True)
	ap.add_argument('--andares', type=int, nargs=2, default=(0, 15))
	ap.add_argument('--npc', action='append', default=[], help='"Nome@x,y,z" (pode repetir)')
	a = ap.parse_args()
	imp = Importador(a)
	ocupados = imp.nossos_pisos()
	areas = imp.ler_canary(ocupados)
	templo = imp.templo()
	larg, alt = imp.gravar(areas, (a.cidade, a.nome, templo))
	n = imp.casas_xml()
	spawns_npcs(a.nome, a.npc)
	for k, v in sorted(imp.st.items()):
		print('  %s: %d' % (k, v))
	print('%s: cidade %d, templo %d,%d,%d, %d casas; mapa %dx%d' % (a.nome, a.cidade, *templo, n, larg, alt))


if __name__ == '__main__':
	main()
