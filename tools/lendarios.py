#!/usr/bin/env python3
"""
FolgaOt - sets lendarios (um por vocacao), premio da quest A Cripta dos Lendarios.

Os itens base sao do Tibia atual que nao caem de nenhum monstro (Soul War, Lion, Falcon, Eldritch...).
Este script reescreve no data/items/items.xml o nome e os atributos de cada peca (python3 tools/lendarios.py).
Se o tools/estender_itens.py for rodado de novo, rode este script depois (e tire os ids de LENDARIOS dos arquivos que ele gera). Level, vocacao, varinhas e bonus de set ficam em
data/scripts/helblazer/lendarios.lua (tabela LENDARIOS_SETS, os mesmos ids daqui).
"""
import re

XML = 'data/items/items.xml'

# id: (artigo, nome, set, atributos)
M = 'skillsword', 'skillaxe', 'skillclub'
def melee(n):
	return [(k, n) for k in M]

PECAS = {
	# ---------------- Knight: Set do Tita
	54156: ('o', 'elmo do tita lendario', 'Tita', [('armor', 15)] + melee(4) + [('absorbpercentphysical', 6), ('absorbpercentdeath', 6)]),
	54157: ('a', 'armadura do tita lendaria', 'Tita', [('armor', 26)] + melee(5) + [('absorbpercentphysical', 10), ('absorbpercentfire', 8)]),
	52617: ('as', 'pernas do tita lendarias', 'Tita', [('armor', 16)] + melee(4) + [('absorbpercentphysical', 7), ('absorbpercentice', 8)]),
	54097: ('as', 'botas do tita lendarias', 'Tita', [('armor', 6), ('speed', 40)] + melee(2) + [('absorbpercentphysical', 6), ('absorbpercentenergy', 6)]),
	54099: ('o', 'bastiao do tita lendario', 'Tita', [('weapontype', 'shield'), ('defense', 52), ('skillshield', 5), ('absorbpercentphysical', 10), ('absorbpercentdeath', 10)]),
	54082: ('a', 'espada do tita lendaria', 'Tita', [('weapontype', 'sword'), ('attack', 64), ('defense', 40), ('skillsword', 6), ('criticalhitchance', 10), ('criticalhitamount', 25), ('lifeleechchance', 100), ('lifeleechamount', 6)]),
	54084: ('o', 'machado do tita lendario', 'Tita', [('weapontype', 'axe'), ('attack', 65), ('defense', 38), ('skillaxe', 6), ('criticalhitchance', 10), ('criticalhitamount', 25), ('lifeleechchance', 100), ('lifeleechamount', 6)]),
	54086: ('o', 'martelo do tita lendario', 'Tita', [('weapontype', 'club'), ('attack', 64), ('defense', 40), ('skillclub', 6), ('criticalhitchance', 10), ('criticalhitamount', 25), ('lifeleechchance', 100), ('lifeleechamount', 6)]),
	# ---------------- Paladin: Set do Falcao
	48715: ('o', 'elmo do falcao lendario', 'Falcao', [('armor', 13), ('skilldist', 4), ('absorbpercentphysical', 6), ('absorbpercentholy', 6)]),
	54094: ('a', 'armadura do falcao lendaria', 'Falcao', [('armor', 22), ('skilldist', 6), ('absorbpercentphysical', 8), ('absorbpercentfire', 10)]),
	48720: ('as', 'pernas do falcao lendarias', 'Falcao', [('armor', 14), ('skilldist', 5), ('absorbpercentphysical', 6), ('absorbpercentice', 8)]),
	54098: ('as', 'botas do falcao lendarias', 'Falcao', [('armor', 5), ('speed', 45), ('skilldist', 2), ('absorbpercentphysical', 5), ('absorbpercentenergy', 6)]),
	54088: ('o', 'arco do falcao lendario', 'Falcao', [('weapontype', 'distance'), ('slottype', 'two-handed'), ('range', 7), ('attack', 12), ('hitchance', 10), ('skilldist', 6), ('criticalhitchance', 10), ('criticalhitamount', 25), ('lifeleechchance', 100), ('lifeleechamount', 5)]),
	54089: ('a', 'besta do falcao lendaria', 'Falcao', [('weapontype', 'distance'), ('slottype', 'two-handed'), ('range', 6), ('attack', 14), ('hitchance', 8), ('skilldist', 6), ('criticalhitchance', 10), ('criticalhitamount', 25), ('lifeleechchance', 100), ('lifeleechamount', 5)]),
	# ---------------- Sorcerer: Set do Arcano
	56670: ('o', 'capuz do arcano lendario', 'Arcano', [('armor', 10), ('magiclevelpoints', 4), ('absorbpercentfire', 8), ('absorbpercentenergy', 6)]),
	54095: ('o', 'manto do arcano lendario', 'Arcano', [('armor', 19), ('magiclevelpoints', 6), ('absorbpercentphysical', 6), ('absorbpercentenergy', 10)]),
	54093: ('as', 'pernas do arcano lendarias', 'Arcano', [('armor', 12), ('magiclevelpoints', 4), ('absorbpercentfire', 8), ('absorbpercentdeath', 6)]),
	54090: ('a', 'varinha do arcano lendaria', 'Arcano', [('weapontype', 'wand'), ('range', 7), ('magiclevelpoints', 6), ('criticalhitchance', 10), ('criticalhitamount', 25), ('manaleechchance', 100), ('manaleechamount', 4)]),
	56672: ('o', 'grimorio do arcano lendario', 'Arcano', [('weapontype', 'shield'), ('defense', 26), ('magiclevelpoints', 6), ('absorbpercentphysical', 6), ('absorbpercentenergy', 6)]),
	# ---------------- Druid: Set da Natureza
	56671: ('o', 'capuz da natureza lendario', 'Natureza', [('armor', 10), ('magiclevelpoints', 4), ('absorbpercentice', 8), ('absorbpercentearth', 6)]),
	54096: ('o', 'manto da natureza lendario', 'Natureza', [('armor', 19), ('magiclevelpoints', 6), ('absorbpercentphysical', 6), ('absorbpercentdeath', 10)]),
	54092: ('as', 'pernas da natureza lendarias', 'Natureza', [('armor', 12), ('magiclevelpoints', 4), ('absorbpercentice', 8), ('absorbpercentdeath', 6)]),
	54091: ('o', 'cajado da natureza lendario', 'Natureza', [('weapontype', 'wand'), ('range', 7), ('magiclevelpoints', 6), ('criticalhitchance', 10), ('criticalhitamount', 25), ('manaleechchance', 100), ('manaleechamount', 4)]),
	56673: ('o', 'tomo da natureza lendario', 'Natureza', [('weapontype', 'shield'), ('defense', 26), ('magiclevelpoints', 6), ('absorbpercentphysical', 6), ('absorbpercentice', 6)]),
	# ---------------- botas dos magos (Arcano e Natureza)
	49424: ('as', 'botas dos magos lendarias', 'Arcano/Natureza', [('armor', 5), ('speed', 40), ('magiclevelpoints', 2), ('absorbpercentphysical', 5), ('absorbpercentdeath', 5)]),
}
VOC = {'Tita': 'Knight', 'Falcao': 'Paladin', 'Arcano': 'Sorcerer', 'Natureza': 'Druid', 'Arcano/Natureza': 'Sorcerer e Druid'}
LENDARIOS = set(PECAS)


def bloco(i, art, nome, set_, attrs, pesoAntigo, slotAntigo):
	linhas = ['\t<item id="%d" article="%s" name="%s">' % (i, art, nome)]
	nome_set = {'Tita': 'do Tita', 'Falcao': 'do Falcao', 'Arcano': 'do Arcano', 'Natureza': 'da Natureza', 'Arcano/Natureza': 'dos Magos'}[set_]
	desc = 'Set Lendario %s (%s, level 600+). Set completo: +10%% de vida e mana. Da quest A Cripta dos Lendarios.' % (nome_set, VOC[set_])
	linhas.append('\t\t<attribute key="description" value="%s" />' % desc)
	tem_slot = any(k == 'slottype' for k, _ in attrs)
	for k, v in attrs:
		linhas.append('\t\t<attribute key="%s" value="%s" />' % (k, v))
	if slotAntigo and not tem_slot and not any(k == 'weapontype' for k, _ in attrs):
		linhas.append('\t\t<attribute key="slottype" value="%s" />' % slotAntigo)
	linhas.append('\t\t<attribute key="showattributes" value="1" />')
	if pesoAntigo:
		linhas.append('\t\t<attribute key="weight" value="%s" />' % pesoAntigo)
	linhas.append('\t</item>')
	return '\n'.join(linhas)


def main():
	s = open(XML, encoding='latin-1').read()
	for i, (art, nome, set_, attrs) in PECAS.items():
		m = re.search(r'\t<item id="%d"[^>]*?(?:/>|>.*?</item>)' % i, s, re.S)
		assert m, i
		velho = m.group(0)
		peso = re.search(r'key="weight" value="(\d+)"', velho)
		slot = re.search(r'key="slottype" value="([^"]+)"', velho)
		s = s[:m.start()] + bloco(i, art, nome, set_, attrs, peso and peso.group(1), slot and slot.group(1)) + s[m.end():]
	open(XML, 'w', encoding='latin-1').write(s)
	print('%d pecas lendarias gravadas no items.xml' % len(PECAS))


if __name__ == '__main__':
	main()
