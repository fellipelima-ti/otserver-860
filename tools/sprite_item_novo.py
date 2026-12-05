#!/usr/bin/env python3
"""
FolgaOt - poe um item novo (com desenho proprio) no Tibia.dat/Tibia.spr do cliente.

Uso:
  python3 tools/sprite_item_novo.py <pasta com Tibia.dat e Tibia.spr> <desenho.rgba> <id do item base> <id novo>

  - desenho.rgba: 32x32 pixels em RGBA cru (4096 bytes), gerado a partir do PNG em cliente/folgaot_sprites/;
  - o item novo copia todas as marcacoes do item base (container, pega, etc.), so troca o desenho;
  - o id novo tem que ser o proximo id de item do Tibia.dat (o servidor ja conhece esse id no items.otb).
Pode rodar de novo: se o item ja estiver la, nao muda nada; se estiver com outro desenho, troca o desenho. So usa a biblioteca padrao do Python.
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ler_dat import ATTR  # noqa: E402


def objetos_dat(d):
	"""Devolve (cabecalho, [(inicio, fim_dos_atributos, fim)], ...) dos itens do Tibia.dat (formato extended)."""
	_, itens, roupas, efeitos, projeteis = struct.unpack('<IHHHH', d[:12])
	p = 12
	lista = []
	for _ in range(100, itens + roupas + efeitos + projeteis + 1):
		ini = p
		while True:
			a = d[p]
			p += 1
			if a == 0xFF:
				break
			nome, tam = ATTR[a]
			if nome == 'market':
				p += 6
				ln = struct.unpack('<H', d[p:p + 2])[0]
				p += 2 + ln + 4
			else:
				p += tam
		fim_attr = p
		w, h = d[p], d[p + 1]
		p += 2
		if w > 1 or h > 1:
			p += 1
		layers, px, py, pz, frames = d[p:p + 5]
		p += 5
		p += 4 * w * h * layers * px * py * pz * frames
		lista.append((ini, fim_attr, p))
	return itens, lista


def codificar(rgba):
	"""Sprite 32x32 no formato do Tibia.spr (sem transparencia parcial): runs de transparente + coloridos."""
	px = [rgba[i * 4:i * 4 + 4] for i in range(1024)]
	corpo = bytearray()
	i = 0
	while i < 1024:
		t = 0
		while i < 1024 and px[i][3] < 128:
			t += 1
			i += 1
		if i >= 1024:
			break
		ini = i
		while i < 1024 and px[i][3] >= 128:
			i += 1
		corpo += struct.pack('<HH', t, i - ini)
		for k in range(ini, i):
			corpo += bytes(px[k][:3])
	return bytes([255, 0, 255]) + struct.pack('<H', len(corpo)) + bytes(corpo)


def main():
	if len(sys.argv) != 5:
		print(__doc__)
		sys.exit(1)
	pasta, desenho, base, novo = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
	dat_c, spr_c = os.path.join(pasta, 'Tibia.dat'), os.path.join(pasta, 'Tibia.spr')
	rgba = open(desenho, 'rb').read()
	assert len(rgba) == 4096, 'o desenho tem que ter 32x32 RGBA (4096 bytes)'
	sprite = codificar(rgba)

	d = open(dat_c, 'rb').read()
	s = open(spr_c, 'rb').read()
	itens, lista = objetos_dat(d)
	n_spr = struct.unpack('<I', s[4:8])[0]

	def sprite_do_item(cid):
		ini, fim_attr, fim = lista[cid - 100]
		sid = struct.unpack('<I', d[fim - 4:fim])[0]
		off = struct.unpack('<I', s[8 + (sid - 1) * 4:12 + (sid - 1) * 4])[0]
		return s[off:off + 5 + struct.unpack('<H', s[off + 3:off + 5])[0]]

	if itens >= novo:
		if sprite_do_item(novo) == sprite:
			print('   item %d (desenho novo) ja esta no cliente' % novo)
			return
		# o item ja existe com o desenho antigo: poe o desenho novo no fim do Tibia.spr e aponta o item para ele
		ini, fim_attr, fim = lista[novo - 100]
		if fim - fim_attr != 7 + 4:
			sys.exit('o id %d ja existe no Tibia.dat e nao e um item simples' % novo)
		novo_sid = n_spr + 1
		tabela = bytearray()
		for i in range(n_spr):
			off = struct.unpack('<I', s[8 + i * 4:12 + i * 4])[0]
			tabela += struct.pack('<I', off + 4 if off else 0)
		dados = s[8 + n_spr * 4:]
		tabela += struct.pack('<I', 8 + (n_spr + 1) * 4 + len(dados))
		s2 = s[:4] + struct.pack('<I', n_spr + 1) + bytes(tabela) + dados + sprite
		d2 = d[:fim - 4] + struct.pack('<I', novo_sid) + d[fim:]
		open(spr_c + '.novo', 'wb').write(s2)
		open(dat_c + '.novo', 'wb').write(d2)
		os.replace(spr_c + '.novo', spr_c)
		os.replace(dat_c + '.novo', dat_c)
		print('   item %d: desenho trocado no cliente' % novo)
		return
	if itens + 1 != novo:
		sys.exit('o Tibia.dat tem %d itens: o id novo tem que ser %d (pediu %d)' % (itens, itens + 1, novo))

	# Tibia.spr: um offset a mais na tabela (todos os dados andam 4 bytes) e o desenho no fim
	novo_sid = n_spr + 1
	tabela = bytearray()
	for i in range(n_spr):
		off = struct.unpack('<I', s[8 + i * 4:12 + i * 4])[0]
		tabela += struct.pack('<I', off + 4 if off else 0)
	dados = s[8 + n_spr * 4:]
	fim_spr = 8 + (n_spr + 1) * 4 + len(dados)
	tabela += struct.pack('<I', fim_spr)
	s2 = s[:4] + struct.pack('<I', n_spr + 1) + bytes(tabela) + dados + sprite

	# Tibia.dat: copia o item base (1x1, 1 quadro) com o sprite novo, logo depois do ultimo item
	ini, fim_attr, fim = lista[base - 100]
	attrs = d[ini:fim_attr]
	obj = attrs + bytes([1, 1, 1, 1, 1, 1, 1]) + struct.pack('<I', novo_sid)
	_, fim_ultimo = lista[itens - 100][0], lista[itens - 100][2]
	cab = bytearray(d[:12])
	cab[4:6] = struct.pack('<H', itens + 1)
	d2 = bytes(cab) + d[12:fim_ultimo] + obj + d[fim_ultimo:]

	open(spr_c + '.novo', 'wb').write(s2)
	open(dat_c + '.novo', 'wb').write(d2)
	os.replace(spr_c + '.novo', spr_c)
	os.replace(dat_c + '.novo', dat_c)
	print('   item novo %d no cliente (desenho em cima do item %d)' % (novo, base))


if __name__ == '__main__':
	main()
