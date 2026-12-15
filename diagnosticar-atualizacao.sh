#!/usr/bin/env bash
# FolgaOt - confere a atualizacao automatica do cliente (rode na VPS, como root, na pasta do servidor):
#   ./diagnosticar-atualizacao.sh
# Testa cada passo: endereco gravado no cliente publicado, lista de arquivos, resposta do atualizar_cliente.php
# (pelo mesmo endereco que o cliente usa), download de um arquivo e se o publicado esta igual ao codigo atual.
DIR="$(cd "$(dirname "$0")" && pwd)"
SITE="/var/www/folgaot"
OK=0; RUIM=0
ok() { echo "  [ok] $*"; OK=$((OK + 1)); }
ruim() { echo "  [PROBLEMA] $*"; RUIM=$((RUIM + 1)); }

echo ">> 1. Cliente publicado em $SITE/cliente_atual"
if [ ! -f "$SITE/cliente_atual/init.lua" ]; then
	ruim "nao existe. Rode: ./publicar-cliente.sh"
	exit 1
fi
URL="$(grep -oP '^\s*folgaotAtualizacao = "\K[^"]+' "$SITE/cliente_atual/init.lua")"
if [ -z "$URL" ]; then
	ruim "o init.lua publicado esta sem endereco de atualizacao. Rode de novo: ./publicar-cliente.sh"
else
	ok "endereco que o cliente usa: $URL"
fi
grep -q "ABERTURA_MS" "$SITE/cliente_atual/init.lua" && ok "init.lua publicado e o novo (logo de 58 s)" || ruim "init.lua publicado e antigo: rode ./publicar-cliente.sh"

echo ">> 2. Lista de arquivos ($SITE/cliente_atual.json)"
if [ -f "$SITE/cliente_atual.json" ]; then
	N="$(python3 -c "import json;print(len(json.load(open('$SITE/cliente_atual.json'))['files']))" 2> /dev/null)"
	ok "$N arquivos, gerada em $(date -r "$SITE/cliente_atual.json" '+%d/%m %H:%M')"
	ULT="$(git -C "$DIR" log -1 --format=%ct -- cliente 2> /dev/null || echo 0)"
	if [ "$(date -r "$SITE/cliente_atual.json" +%s)" -lt "$ULT" ]; then
		ruim "a lista e mais velha que a ultima mudanca do cliente no codigo ($(date -d @"$ULT" '+%d/%m %H:%M')). Rode ./publicar-cliente.sh"
	fi
else
	ruim "nao existe. Rode ./publicar-cliente.sh"
fi

echo ">> 3. Arquivos publicados iguais ao codigo atual"
DIF=0
for f in mods/folgaot_prey/folgaot_prey.lua mods/folgaot_diario/folgaot_diario.lua mods/folgaot_cyclopedia/folgaot_cyclopedia.lua modules/game_shop/game_shop.otui; do
	if [ ! -f "$SITE/cliente_atual/$f" ] || ! cmp -s "$DIR/cliente/$f" "$SITE/cliente_atual/$f"; then
		echo "     diferente ou faltando: $f"; DIF=1
	fi
done
[ $DIF = 0 ] && ok "mods novos publicados" || ruim "o publicado nao e o codigo atual: rode git fetch/reset e depois ./publicar-cliente.sh"

if [ -n "$URL" ]; then
	echo ">> 4. Resposta do site (como o cliente pergunta)"
	R="$(curl -s -m 30 -w '\n%{http_code}' -X POST -H 'Content-Type: application/json' -d '{"platform":"WIN32-WGL"}' "$URL")"
	COD="$(echo "$R" | tail -1)"; CORPO="$(echo "$R" | sed '$d')"
	if [ "$COD" != "200" ]; then
		ruim "o endereco respondeu HTTP $COD (o cliente desiste). Confira o dominio/HTTPS e rode ./publicar-cliente.sh"
	else
		BASE="$(echo "$CORPO" | python3 -c "import json,sys;d=json.load(sys.stdin);print(d.get('url',''));print(len(d.get('files',{})), file=sys.stderr);print(d.get('error',''), file=sys.stderr)" 2> /tmp/folgaot_diag.txt)"
		if [ -z "$BASE" ]; then
			ruim "resposta sem lista de arquivos: $(cat /tmp/folgaot_diag.txt | tr '\n' ' ')"
		else
			ok "respondeu com $(head -1 /tmp/folgaot_diag.txt) arquivos; downloads em $BASE"
			echo ">> 5. Download de um arquivo (como o cliente baixa)"
			C1="$(curl -s -m 30 "$BASE/init.lua" | python3 -c "import sys,zlib;print(format(zlib.crc32(sys.stdin.buffer.read())&0xffffffff,'x'))")"
			C2="$(python3 -c "import json;print(json.load(open('$SITE/cliente_atual.json'))['files']['/init.lua'])")"
			[ "$C1" = "$C2" ] && ok "init.lua baixa certo (crc $C1)" || ruim "init.lua baixado com crc $C1, a lista diz $C2 (cache/proxy ou caminho errado)"
			J="$(cd "$SITE/cliente_atual" && find data modules mods -name '*.json' 2> /dev/null | head -1)"
			if [ -n "$J" ]; then
				COD2="$(curl -s -o /dev/null -m 30 -w '%{http_code}' "$BASE/$J")"
				[ "$COD2" = "200" ] && ok "arquivos .json liberados no nginx" || ruim "$J respondeu HTTP $COD2 (nginx bloqueando .json). Rode ./publicar-cliente.sh de novo"
			fi
		fi
	fi
fi

echo
if [ $RUIM = 0 ]; then
	echo "Tudo certo do lado do site. Se um cliente ainda nao atualiza, ele foi instalado antes da atualizacao automatica"
	echo "existir: baixe e instale de novo uma vez pelo site (FolgaOt-Instalador.exe); dali em diante atualiza sozinho."
	echo "No PC do jogador, o motivo fica em %LOCALAPPDATA%\\FolgaOt\\otclient.log (linha '[FolgaOt] atualizacao automatica')."
else
	echo "$RUIM problema(s) acima. Corrija e rode este diagnostico de novo."
fi
