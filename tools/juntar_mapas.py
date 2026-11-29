#!/usr/bin/env python3
"""
FolgaOt - junta dois mapas .otbm num so (mapas que nao se sobrepoem).

Uso:
  python3 tools/juntar_mapas.py NOSSO.otbm GLOBAL.otbm SAIDA.otbm --casa-offset 10000 --cidade-offset 5 [--pular-cidades 14,19]

- Copia as areas de tiles dos dois mapas byte a byte (rapido, pouca memoria).
- Nas casas do mapa GLOBAL soma --casa-offset ao numero da casa.
- Junta as cidades: as do GLOBAL ganham --cidade-offset no numero.
- Junta os waypoints.
- O cabecalho (versao dos itens, descricao, arquivos de spawn/casas) vem do NOSSO mapa.
"""
import argparse
import struct
import sys

ESC, START, END = 0xFD, 0xFE, 0xFF
T_ROOT, T_MAPDATA, T_TILEAREA, T_TILE, T_ITEM = 0, 2, 4, 5, 6
T_TOWNS, T_TOWN, T_HOUSETILE, T_WAYPOINTS, T_WAYPOINT = 12, 13, 14, 15, 16


def escapar(dados):
	out = bytearray()
	for b in dados:
		if b in (ESC, START, END):
			out.append(ESC)
		out.append(b)
	return bytes(out)


class Leitor:
	def __init__(self, caminho):
		self.d = open(caminho, 'rb').read()
		self.p = 4  # pula o identificador do arquivo

	def ler_props(self, n):
		"""Le n bytes de propriedades (tirando os escapes) e devolve-os."""
		out = bytearray()
		while len(out) < n:
			b = self.d[self.p]
			if b == ESC:
				out.append(self.d[self.p + 1])
				self.p += 2
			elif b in (START, END):
				raise ValueError('propriedades acabaram antes do esperado em %d' % self.p)
			else:
				out.append(b)
				self.p += 1
		return bytes(out)

	def props_ate_filho(self):
		"""Le todas as propriedades do no atual ate o primeiro filho ou o fim."""
		out = bytearray()
		while True:
			b = self.d[self.p]
			if b == ESC:
				out.append(self.d[self.p + 1])
				self.p += 2
			elif b in (START, END):
				return bytes(out)
			else:
				out.append(b)
				self.p += 1

	def pular_no_cru(self):
		"""Avanca sobre um no inteiro (a partir do START) e devolve os bytes crus."""
		ini = self.p
		assert self.d[self.p] == START
		prof = 0
		d = self.d
		p = self.p
		while True:
			b = d[p]
			if b == ESC:
				p += 2
				continue
			if b == START:
				prof += 1
			elif b == END:
				prof -= 1
				if prof == 0:
					p += 1
					break
			p += 1
		self.p = p
		return d[ini:p]


def copiar_tile_removendo(leitor, saida, ids_remover):
	"""Copia um TILE/HOUSETILE pulando os itens (filhos) cujo id esta em ids_remover."""
	d = leitor.d
	tipo = d[leitor.p + 1]
	leitor.p += 2
	saida.write(bytes([START, tipo]) + escapar(leitor.props_ate_filho()))
	removidos = 0
	while d[leitor.p] == START:
		if d[leitor.p + 1] == T_ITEM:
			ini = leitor.p
			leitor.p += 2
			pr = leitor.ler_props(2)
			iid = struct.unpack('<H', pr)[0]
			leitor.p = ini
			cru = leitor.pular_no_cru()
			if iid in ids_remover:
				removidos += 1
				continue
			saida.write(cru)
		else:
			saida.write(leitor.pular_no_cru())
	assert d[leitor.p] == END
	saida.write(bytes([END]))
	leitor.p += 1
	return removidos


REMOVIDOS = [0]
TRADUZIDOS = [0]


def copiar_item_traduzindo(leitor, saida, tab):
	"""Copia um no ITEM (e os itens dentro dele) trocando o id pela tabela."""
	d = leitor.d
	leitor.p += 2
	pr = leitor.props_ate_filho()
	iid = struct.unpack('<H', pr[:2])[0]
	novo = tab.get(iid)
	if novo is not None:
		pr = struct.pack('<H', novo) + pr[2:]
		TRADUZIDOS[0] += 1
	saida.write(bytes([START, T_ITEM]) + escapar(pr))
	while d[leitor.p] == START:
		if d[leitor.p + 1] == T_ITEM:
			copiar_item_traduzindo(leitor, saida, tab)
		else:
			saida.write(leitor.pular_no_cru())
	assert d[leitor.p] == END
	saida.write(bytes([END]))
	leitor.p += 1


def copiar_area_completa(leitor, saida, casa_offset, remover, tab):
	"""Copia um TILE_AREA abrindo cada tile: casas (+offset), remocoes e traducao de ids."""
	d = leitor.d
	saida.write(bytes([START, T_TILEAREA]))
	leitor.p += 2
	pa = leitor.props_ate_filho()
	bx, by, bz = struct.unpack('<HHB', pa[:5])
	saida.write(escapar(pa))
	casas = 0
	while d[leitor.p] == START:
		tipo = d[leitor.p + 1]
		if tipo not in (T_TILE, T_HOUSETILE):
			saida.write(leitor.pular_no_cru())
			continue
		leitor.p += 2
		pr = bytearray(leitor.props_ate_filho())
		pos = (bx + pr[0], by + pr[1], bz)
		i = 2
		if tipo == T_HOUSETILE:
			casa = struct.unpack('<I', pr[2:6])[0] + casa_offset
			pr[2:6] = struct.pack('<I', casa)
			casas += 1
			i = 6
		while i < len(pr):  # atributos do tile: 3 = flags (u32), 9 = item inline (u16)
			a = pr[i]
			i += 1
			if a == 3:
				i += 4
			elif a == 9:
				iid = struct.unpack('<H', pr[i:i + 2])[0]
				if iid in tab:
					pr[i:i + 2] = struct.pack('<H', tab[iid])
					TRADUZIDOS[0] += 1
				i += 2
			else:
				break
		saida.write(bytes([START, tipo]) + escapar(bytes(pr)))
		ids_rem = remover.get(pos, ())
		while d[leitor.p] == START:
			if d[leitor.p + 1] == T_ITEM:
				if ids_rem:
					ini = leitor.p
					leitor.p += 2
					iid = struct.unpack('<H', leitor.ler_props(2))[0]
					leitor.p = ini
					if iid in ids_rem:
						leitor.pular_no_cru()
						REMOVIDOS[0] += 1
						continue
				copiar_item_traduzindo(leitor, saida, tab)
			else:
				saida.write(leitor.pular_no_cru())
		assert d[leitor.p] == END
		saida.write(bytes([END]))
		leitor.p += 1
	assert d[leitor.p] == END
	saida.write(bytes([END]))
	leitor.p += 1
	return casas


def copiar_area(leitor, saida, casa_offset, remover=None):
	"""Copia um TILE_AREA; nas HOUSETILE soma casa_offset ao numero da casa; tira itens de 'remover'."""
	d = leitor.d
	assert d[leitor.p] == START and d[leitor.p + 1] == T_TILEAREA
	remover = remover or {}
	if casa_offset == 0 and not remover:
		saida.write(leitor.pular_no_cru())
		return 0
	casas = 0
	saida.write(bytes([START, T_TILEAREA]))
	leitor.p += 2
	pa = leitor.props_ate_filho()
	bx, by, bz = struct.unpack('<HHB', pa[:5])
	saida.write(escapar(pa))  # x, y, z da area
	while d[leitor.p] == START:
		tipo = d[leitor.p + 1]
		if remover:
			# posicao do tile: 2 primeiros bytes das propriedades (podem estar escapados)
			ini = leitor.p
			leitor.p += 2
			xy = leitor.ler_props(2)
			leitor.p = ini
			pos = (bx + xy[0], by + xy[1], bz)
			if pos in remover and tipo != T_HOUSETILE:
				REMOVIDOS[0] += copiar_tile_removendo(leitor, saida, remover[pos])
				continue
		if tipo == T_HOUSETILE and casa_offset:
			leitor.p += 2
			cab = leitor.ler_props(6)  # x(1) y(1) casa(4)
			casa = struct.unpack('<I', cab[2:6])[0] + casa_offset
			saida.write(bytes([START, T_HOUSETILE]) + escapar(cab[:2] + struct.pack('<I', casa)))
			# o resto do tile (atributos e itens) vai cru ate o END dele
			ini = leitor.p
			prof = 1
			p = leitor.p
			while True:
				b = d[p]
				if b == ESC:
					p += 2
					continue
				if b == START:
					prof += 1
				elif b == END:
					prof -= 1
					if prof == 0:
						p += 1
						break
				p += 1
			saida.write(d[ini:p])
			leitor.p = p
			casas += 1
		else:
			saida.write(leitor.pular_no_cru())
	assert d[leitor.p] == END
	saida.write(bytes([END]))
	leitor.p += 1
	return casas


def ler_cidades(leitor, offset, pular):
	"""Le o no TOWNS e devolve lista de (id, nome, x, y, z)."""
	d = leitor.d
	leitor.p += 2  # START, TOWNS
	leitor.props_ate_filho()
	cidades = []
	while d[leitor.p] == START:
		leitor.p += 2  # START, TOWN
		pr = leitor.props_ate_filho()
		tid = struct.unpack('<I', pr[0:4])[0]
		ln = struct.unpack('<H', pr[4:6])[0]
		nome = pr[6:6 + ln]
		x, y, z = struct.unpack('<HHB', pr[6 + ln:11 + ln])
		while d[leitor.p] == START:  # (sem filhos normalmente)
			leitor.pular_no_cru()
		assert d[leitor.p] == END
		leitor.p += 1
		if tid not in pular:
			cidades.append((tid + offset, nome, x, y, z))
	assert d[leitor.p] == END
	leitor.p += 1
	return cidades


def ler_waypoints(leitor):
	d = leitor.d
	leitor.p += 2
	leitor.props_ate_filho()
	wps = []
	while d[leitor.p] == START:
		wps.append(leitor.pular_no_cru())
	assert d[leitor.p] == END
	leitor.p += 1
	return wps


def abrir_mapa(caminho):
	l = Leitor(caminho)
	d = l.d
	assert d[l.p] == START and d[l.p + 1] == T_ROOT
	l.p += 2
	cab = l.props_ate_filho()
	versao, larg, alt, maj, mino = struct.unpack('<IHHII', cab[:16])
	assert d[l.p] == START and d[l.p + 1] == T_MAPDATA
	l.p += 2
	props_mapa = l.props_ate_filho()
	return l, (versao, larg, alt, maj, mino), props_mapa


def processar_filhos(l, saida, casa_offset, cid_offset, pular, remover=None, tab=None):
	"""Copia as areas e devolve (cidades, waypoints, n_areas, n_casas)."""
	d = l.d
	cidades, wps, areas, casas = [], [], 0, 0
	while d[l.p] == START:
		tipo = d[l.p + 1]
		if tipo == T_TILEAREA:
			if tab:
				casas += copiar_area_completa(l, saida, casa_offset, remover or {}, tab)
			else:
				casas += copiar_area(l, saida, casa_offset, remover)
			areas += 1
		elif tipo == T_TOWNS:
			cidades = ler_cidades(l, cid_offset, pular)
		elif tipo == T_WAYPOINTS:
			wps = ler_waypoints(l)
		else:
			print('  aviso: no desconhecido tipo %d copiado como esta' % tipo)
			saida.write(l.pular_no_cru())
	return cidades, wps, areas, casas


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument('nosso')
	ap.add_argument('global_')
	ap.add_argument('saida')
	ap.add_argument('--casa-offset', type=int, default=10000)
	ap.add_argument('--cidade-offset', type=int, default=5)
	ap.add_argument('--pular-cidades', default='', help='ids (do mapa global) de cidades para nao incluir')
	ap.add_argument('--traduzir', default='', help='tabela JSON {id_origem: id_nosso} (tools/tabela_traducao.py) para os itens do mapa GLOBAL')
	ap.add_argument('--remover-itens', default='', help='arquivo com linhas "x,y,z,itemid" (itens do mapa GLOBAL a tirar)')
	a = ap.parse_args()
	pular = set(int(x) for x in a.pular_cidades.split(',') if x.strip())
	remover = {}
	if a.remover_itens:
		for linha in open(a.remover_itens):
			linha = linha.split('#')[0].strip()
			if linha:
				x, y, z, iid = (int(v) for v in linha.split(','))
				remover.setdefault((x, y, z), set()).add(iid)

	l1, cab1, props1 = abrir_mapa(a.nosso)
	l2, cab2, _ = abrir_mapa(a.global_)
	print('nosso:  versao %d, %dx%d, itens %d.%d' % cab1)
	print('global: versao %d, %dx%d, itens %d.%d' % cab2)

	with open(a.saida, 'wb') as s:
		s.write(b'\x00\x00\x00\x00')
		cab = struct.pack('<IHHII', cab1[0], max(cab1[1], cab2[1]), max(cab1[2], cab2[2]), cab1[3], cab1[4])
		s.write(bytes([START, T_ROOT]) + escapar(cab))
		s.write(bytes([START, T_MAPDATA]) + escapar(props1))
		c1, w1, a1, h1 = processar_filhos(l1, s, 0, 0, set())
		tab = None
		if a.traduzir:
			import json
			tab = {int(k): v for k, v in json.load(open(a.traduzir)).items()}
		c2, w2, a2, h2 = processar_filhos(l2, s, a.casa_offset, a.cidade_offset, pular, remover, tab)
		ids = [c[0] for c in c1 + c2]
		if len(ids) != len(set(ids)):
			sys.exit('ERRO: numeros de cidade repetidos; aumente --cidade-offset')
		s.write(bytes([START, T_TOWNS]))
		for tid, nome, x, y, z in c1 + c2:
			s.write(bytes([START, T_TOWN]) + escapar(struct.pack('<IH', tid, len(nome)) + nome + struct.pack('<HHB', x, y, z)) + bytes([END]))
		s.write(bytes([END]))
		if w1 or w2:
			s.write(bytes([START, T_WAYPOINTS]))
			for w in w1 + w2:
				s.write(w)
			s.write(bytes([END]))
		s.write(bytes([END, END]))  # fim do MAPDATA e do ROOT

	print('areas: %d nossas + %d globais | casas globais renumeradas (tiles): %d' % (a1, a2, h2))
	print('cidades:')
	for tid, nome, x, y, z in c1 + c2:
		print('  %3d %-16s %d, %d, %d' % (tid, nome.decode('latin-1'), x, y, z))
	print('waypoints: %d + %d' % (len(w1), len(w2)))
	if remover:
		print('itens removidos: %d (de %d pedidos)' % (REMOVIDOS[0], sum(len(v) for v in remover.values())))
	if a.traduzir:
		print('itens traduzidos (id do mapa global -> nosso): %d' % TRADUZIDOS[0])


if __name__ == '__main__':
	main()
