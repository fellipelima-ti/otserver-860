"""FolgaOt - trocas comuns aos conversores de scripts do Canary (portar_quests_canary.py, portar_soul_war.py)."""
import re

MARCA = '-- FolgaOt: no Canary o dano chega positivo'


def dano_positivo(s):
	"""No Canary o onHealthChange/onManaChange recebe o dano positivo; no nosso TFS chega negativo (cura positiva).
	Poe no comeco de cada um: dano = math.abs(dano) (o retorno o servidor ja trata com abs)."""
	def troca(m):
		params = [p.strip() for p in m.group(2).split(',')]
		if len(params) < 5 or MARCA in s[m.end():m.end() + 200]:
			return m.group(0)
		p, sec = params[2], params[4]
		return m.group(0) + '\t%s, %s = math.abs(%s), math.abs(%s) %s\n' % (p, sec, p, sec, MARCA)
	return re.sub(r'(function\s+[\w.]+\.on(?:Health|Mana)Change\(([^)]*)\)[^\n]*\n)', troca, s)
