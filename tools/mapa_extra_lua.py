#!/usr/bin/env python3
"""
FolgaOt - converte mapas extras do Canary (world changes: lua cheia da Grimvale...) em tabelas Lua de pisos.

Uso (na pasta do servidor):
  python3 tools/mapa_extra_lua.py <saida.lua> <NomeDaTabela> <caminho do Canary para o Game.loadMap>=<arquivo.otbm> [...]

Para cada mapa grava os pisos dele (ids do cliente -> ids do nosso servidor) e, com o nome "original", a mesma area
do nosso data/world/forgotten.otbm (para voltar ao normal depois). Cada piso: {x, y, z, "chao item item..."}, com
"IDxN" = quantidade, "ID>x,y,z" = destino de teleport e "ID@aid" = action id.
O Game.loadMap de data/scripts/lib/mapas_extra.lua troca o conteudo dos pisos com o jogo rodando.
"""
import struct
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from importar_regiao_canary import ler_regioes, A_AID, A_TELE, A_COUNT  # noqa: E402

MAPA = 'data/world/forgotten.otbm'


def texto(itens):
	partes = []
	for iid, at, _filhos in itens:
		s = str(iid)
		for a, v in at:
			if a == A_COUNT and v[0] > 1:
				s += 'x%d' % v[0]
			elif a == A_TELE:
				s += '>%d,%d,%d' % struct.unpack('<HHB', v)
			elif a == A_AID:
				s += '@%d' % struct.unpack('<H', v)[0]
		partes.append(s)
	return ' '.join(partes)


def main():
	saida, tabela = sys.argv[1], sys.argv[2]
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	mapas = {}
	for arg in sys.argv[3:]:
		chave, arq = arg.split('=', 1)
		tiles, sem = ler_regioes(arq, [(0, 0, 0, 65535, 65535, 15)], c2s)
		mapas[chave] = tiles
		if sem:
			print('%s: %d ids que o nosso cliente nao desenha (ficaram de fora)' % (chave, len(sem)))
	posicoes = set()
	for t in mapas.values():
		posicoes |= set(t)
	xs = [p[0] for p in posicoes]
	ys = [p[1] for p in posicoes]
	zs = [p[2] for p in posicoes]
	caixa = (min(xs), min(ys), min(zs), max(xs), max(ys), max(zs))
	ident = {i: i for i in range(65536)}
	nosso, _ = ler_regioes(MAPA, [caixa], ident)
	mapas['original'] = {p: v for p, v in nosso.items() if p in posicoes}
	with open(saida, 'w') as f:
		f.write('-- FolgaOt: gerado por tools/mapa_extra_lua.py (nao editar a mao)\n')
		f.write('-- pisos de mapas extras do Canary: {x, y, z, "chao item..."}; "IDxN" quantidade, "ID>x,y,z" teleport, "ID@aid" action id\n')
		f.write('%s = {\n' % tabela)
		for chave, tiles in mapas.items():
			f.write('\t[%r] = {\n' % chave)
			for (x, y, z), (_flags, itens) in sorted(tiles.items()):
				f.write('\t\t{%d,%d,%d,"%s"},\n' % (x, y, z, texto(itens)))
			f.write('\t},\n')
		f.write('}\n')
		f.write('for caminho, pisos in pairs(%s) do\n\tif caminho ~= "original" then\n\t\tCanaryMapasExtra[caminho] = pisos\n\tend\nend\n' % tabela)
	print('%s: %s' % (saida, ', '.join('%s %d pisos' % (k, len(v)) for k, v in mapas.items())))


if __name__ == '__main__':
	main()
