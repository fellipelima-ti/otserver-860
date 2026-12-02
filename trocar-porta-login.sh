#!/usr/bin/env bash
# FolgaOt - troca a porta de login do servidor (padrao 7171), para quando a 7171 e bloqueada
# por alguma internet/firewall. Ajusta o servidor, o firewall e republica o cliente do site.
# Uso (como root, na pasta do servidor):  ./trocar-porta-login.sh 7175
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PORTA="${1:-}"
if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi
if ! [[ "$PORTA" =~ ^[0-9]+$ ]] || [ "$PORTA" -lt 1024 ] || [ "$PORTA" -gt 65535 ] || [ "$PORTA" = "7172" ]; then
	echo "Uso: ./trocar-porta-login.sh 7175   (uma porta de 1024 a 65535, diferente da 7172 do jogo)"
	exit 1
fi

echo ">> Servidor: porta de login $PORTA"
sed -i -E "s/^loginProtocolPort = [0-9]+/loginProtocolPort = $PORTA/" "$DIR/config.lua"
grep '^loginProtocolPort' "$DIR/config.lua"

if command -v ufw > /dev/null && ufw status | grep -q "Status: active"; then
	ufw allow "$PORTA/tcp" > /dev/null
	echo ">> Firewall da VPS: porta $PORTA liberada"
fi

echo ">> Reiniciando o servidor (leva um tempo carregando o mapa)..."
systemctl restart helblazer

if [ -d /var/www/folgaot ]; then
	echo ">> Republicando o cliente do site com a porta nova..."
	"$DIR/publicar-cliente.sh"
fi

echo
echo "=============================================="
echo " Porta de login agora: $PORTA (o jogo continua na 7172)"
echo " Se a hospedagem tiver firewall no painel, libere TCP $PORTA la tambem."
echo " Todos precisam baixar o cliente de novo no site (ou mudar a porta para $PORTA)."
echo " Teste no PC (PowerShell): Test-NetConnection IP_DA_VPS -Port $PORTA"
echo "=============================================="
