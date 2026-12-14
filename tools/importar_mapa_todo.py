#!/usr/bin/env python3
"""
FolgaOt - traz TUDO do mapa do Canary que o nosso mapa ainda nao tem.

Uso (na pasta do servidor, depois de tools/estender_itens.py; pode ser depois do cidades_canary.sh):
  python3 tools/importar_mapa_todo.py <otservbr.otbm> <pasta do canary>

- Copia cada piso do Canary onde o nosso mapa nao tem piso (nunca apaga nada nosso).
- Cidades: as que tem o mesmo nome de uma nossa usam a nossa (depots e casas vao para ela);
  as outras (Feyrist, Bounac, Marapur...) viram cidades novas, se o templo delas veio para o mapa.
  Dawnport e Island of Destiny (tutoriais) nao viram cidade.
- Casas: numero + 20000 no forgotten-house.xml (marcadores "MAPA CANARY").
- Itens que o nosso cliente nao desenha ficam de fora; piso sem chao desenhavel fica de fora.
- Tira unique ids e action ids de quest (menos de portas); os portais continuam.
"""
import re
import struct
import sys
import xml.etree.ElementTree as ET
from types import SimpleNamespace
from xml.sax.saxutils import quoteattr

sys.path.insert(0, __file__.rsplit('/', 1)[0])
import importar_cidade as ic  # noqa: E402
from juntar_mapas import Leitor, escapar, START, END, T_MAPDATA, T_TILEAREA, T_TOWNS, T_TOWN, T_ITEM  # noqa: E402

PULAR_CIDADES = {'dawnport tutorial', 'island of destiny', 'dawnport'}
CIDADE_PADRAO = 7  # Thais: depot/casa de cidade que nao existe aqui


def cidades_do_mapa(caminho):
	L = Leitor(caminho)
	d = L.d
	L.p += 2
	L.props_ate_filho()
	L.p += 2
	L.props_ate_filho()
	out = []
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
			nome = pr[6:6 + ln].decode('latin-1')
			out.append((tid, nome, struct.unpack('<HHB', pr[6 + ln:11 + ln])))
			L.p += 1
		break
	return out


class ImportadorTudo(ic.Importador):
	def __init__(self, a, mapa_cidades):
		super().__init__(a)
		self.mapa_cidades = mapa_cidades  # cidade do canary -> nossa

	def dentro(self, x, y):
		return True

	def item(self, cid, attrs, filhos):
		novos = []
		for at, v in attrs:
			if at == 1:
				at = 7
			if at == ic.A_DEPOT:
				v = struct.pack('<H', self.mapa_cidades.get(struct.unpack('<H', v)[0], CIDADE_PADRAO))
			novos.append((at, v))
		# o depot ja vem traduzido; evita que a classe base troque pelo numero de uma cidade so
		sid = self.mapa.get(cid)
		if sid is None:
			self.st['item sem desenho no nosso cliente (tirado)'] += 1
			return b''
		saida = []
		for at, v in novos:
			if at == ic.A_UID:
				self.st['unique id tirado'] += 1
				continue
			if at == ic.A_AID and cid not in self.portas:
				self.st['action id tirado'] += 1
				continue
			saida.append(bytes([at]) + v)
		props = struct.pack('<H', sid) + b''.join(saida)
		return bytes([START, T_ITEM]) + escapar(props) + b''.join(filhos) + bytes([END])


def gravar(areas, cidades_novas, larg_min, alt_min):
	L = Leitor(ic.MAPA)
	d = L.d
	out = bytearray(d[:4])
	L.p += 2
	cab = bytearray(L.props_ate_filho())
	versao, larg, alt = struct.unpack('<IHH', cab[:8])
	larg, alt = max(larg, larg_min), max(alt, alt_min)
	cab[4:8] = struct.pack('<HH', larg, alt)
	out += bytes([START, 0]) + escapar(bytes(cab))
	L.p += 2
	out += bytes([START, T_MAPDATA]) + escapar(L.props_ate_filho())
	for (bx, by, bz), pisos in sorted(areas.items()):
		out += bytes([START, T_TILEAREA]) + escapar(struct.pack('<HHB', bx, by, bz)) + b''.join(pisos) + bytes([END])
	novos_ids = {c[0] for c in cidades_novas}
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
				if tid not in novos_ids:
					out += cru
			for tid, nome, pos in cidades_novas:
				n = nome.encode('latin-1')
				out += bytes([START, T_TOWN]) + escapar(struct.pack('<IH', tid, len(n)) + n + struct.pack('<HHB', *pos)) + bytes([END])
			out += bytes([END])
			L.p += 1
		else:
			out += L.pular_no_cru()
	out += d[L.p:]
	open(ic.MAPA, 'wb').write(out)
	return larg, alt


def main():
	if len(sys.argv) < 3:
		print(__doc__)
		sys.exit(1)
	otbm, canary = sys.argv[1], sys.argv[2]
	L = Leitor(otbm)
	L.p += 2
	_, larg_c, alt_c = struct.unpack('<IHH', L.props_ate_filho()[:8])

	nossas = cidades_do_mapa(ic.MAPA)
	por_nome = {n.lower(): tid for tid, n, _ in nossas}
	proximo = max(tid for tid, _, _ in nossas) + 1
	a = SimpleNamespace(otbm=otbm, canary=canary, area=(0, 0, 65535, 65535), andares=(0, 15), cidade=CIDADE_PADRAO, nome='MAPA CANARY')
	mapa_cidades, candidatas = {}, []
	for tid, nome, pos in cidades_do_mapa(otbm):
		if nome.lower() in por_nome:
			mapa_cidades[tid] = por_nome[nome.lower()]
		elif nome.lower() not in PULAR_CIDADES:
			candidatas.append((tid, nome, pos))

	imp = ImportadorTudo(a, mapa_cidades)
	print('lendo o nosso mapa...')
	ocupados = imp.nossos_pisos()
	print('copiando do Canary...')
	areas = imp.ler_canary(ocupados)
	# cidade nova so se o templo veio (ou ja existe piso nosso la)
	novas = []
	for tid, nome, pos in candidatas:
		bx, by = pos[0] & 0xFF00, pos[1] & 0xFF00
		tem = (pos in ocupados) or any(
			True for p in areas.get((bx, by, pos[2]), []) if p[2] == pos[0] - bx and p[3] == pos[1] - by)
		if tem:
			mapa_cidades[tid] = proximo
			novas.append((proximo, nome, pos))
			proximo += 1
		else:
			print('  cidade %s fica de fora (templo nao veio)' % nome)
	larg, alt = gravar(areas, novas, (larg_c // 256 + 1) * 256, (alt_c // 256 + 1) * 256)

	# casas
	# rodar de novo (ex.: depois do tools/estender_itens15.py) so ACRESCENTA as casas novas, num bloco proprio:
	# as casas da primeira vez continuam no bloco "MAPA CANARY"
	s = open(ic.CASAS, encoding='latin-1').read()
	marca = 'MAPA CANARY' if '<!-- MAPA CANARY INICIO -->' not in s else 'MAPA CANARY %d' % (len(re.findall(r'<!-- MAPA CANARY(?: \d+)? INICIO -->', s)) + 1)
	ja = set(int(h) for h in re.findall(r'houseid="(\d+)"', s))
	linhas = []
	for el in ET.parse(canary + '/data-otservbr-global/world/otservbr-house.xml').getroot().iter('house'):
		hid = int(el.get('houseid'))
		if hid not in imp.casas or hid + ic.CASA_OFFSET in ja:
			continue
		linhas.append('\t<house name=%s houseid="%d" entryx="%s" entryy="%s" entryz="%s" rent="%s" townid="%d" size="%s" />' % (
			quoteattr(el.get('name')), hid + ic.CASA_OFFSET, el.get('entryx'), el.get('entryy'), el.get('entryz'),
			el.get('rent'), mapa_cidades.get(int(el.get('townid')), CIDADE_PADRAO), el.get('size')))
	if linhas:
		i = s.rfind('</houses>')
		s = s[:i].rstrip() + '\n\t<!-- %s INICIO -->\n' % marca + '\n'.join(linhas) + '\n\t<!-- %s FIM -->\n' % marca + s[i:]
	open(ic.CASAS, 'w', encoding='latin-1').write(s)

	for k, v in sorted(imp.st.items()):
		print('  %s: %d' % (k, v))
	print('cidades novas: %s' % ', '.join('%s (%d)' % (n, t) for t, n, _ in novas))
	print('casas novas: %d; mapa %dx%d' % (len(linhas), larg, alt))


if __name__ == '__main__':
	main()
