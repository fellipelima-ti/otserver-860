#!/usr/bin/env python3
"""
FolgaOt - aplica os precos da planilha da store como precos padrao do servidor.

Uso (na pasta do servidor):  python3 tools/aplicar_precos.py docs/store_precos_folgaot.xlsx
Le a aba "Store": usa a coluna "Preco novo (FOC)" quando preenchida, senao "Preco atual (FOC)",
e grava data/lib/core/helblazer_precos.lua. Precos mudados no jogo com /preco continuam valendo por cima.
"""
import sys
from openpyxl import load_workbook

SAIDA = 'data/lib/core/helblazer_precos.lua'


def chave(nome):
	# igual ao folgaotChavePreco do Lua (arquivo em latin-1): minusculas, so a-z e 0-9
	b = str(nome).encode('latin-1', 'replace').lower()
	return ''.join(chr(c) for c in b if 48 <= c <= 57 or 97 <= c <= 122)


def main():
	if len(sys.argv) < 2:
		print(__doc__)
		sys.exit(1)
	ws = load_workbook(sys.argv[1], data_only=True)['Store']
	linhas = ['-- FolgaOt: precos padrao da store (gerado por tools/aplicar_precos.py a partir da planilha; nao edite a mao)',
		'-- [chave do nome] = preco em FOC. O /preco no jogo vale por cima destes.',
		'FOLGAOT_PRECOS_PADRAO = {']
	n = 0
	for r in ws.iter_rows(min_row=2, values_only=True):
		if not r or not r[1]:
			continue
		preco = r[4] if r[4] not in (None, '') else r[3]
		try:
			preco = int(preco)
		except (TypeError, ValueError):
			continue
		linhas.append('\t["%s"] = %d, -- %s / %s' % (chave(r[1]), preco, r[0], r[1]))
		n += 1
	linhas.append('}')
	open(SAIDA, 'w', encoding='latin-1', errors='replace').write('\n'.join(linhas) + '\n')
	print('precos aplicados: %d -> %s' % (n, SAIDA))


if __name__ == '__main__':
	main()
