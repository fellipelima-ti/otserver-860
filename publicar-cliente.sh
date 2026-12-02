#!/usr/bin/env bash
# FolgaOt - monta o OTClient do FolgaOt e publica para download no site (pagina "Baixar cliente").
# Uso na VPS, como root (depois do install.sh e do instalar-site.sh):
#   cd /opt/helblazer && ./publicar-cliente.sh [IP_OU_DOMINIO_DO_JOGO]
# Sem parametro usa o IP do config.lua. O arquivo fica em https://SEU_SITE/downloads/FolgaOt.zip
# Rode de novo sempre que mudar algo do cliente (o zip antigo e trocado).
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SITE="/var/www/folgaot"
PASTA="$SITE/downloads"

if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi
if [ ! -d "$SITE" ]; then
	echo "O site ainda nao esta instalado. Rode antes: ./instalar-site.sh"
	exit 1
fi

HOST="${1:-}"
if [ -z "$HOST" ]; then
	HOST="$(grep -oP '^ip = "\K[^"]*' "$DIR/config.lua" 2> /dev/null || true)"
fi
if [ -z "$HOST" ] || [ "$HOST" = "127.0.0.1" ]; then
	echo "Diga o IP (ou dominio) que os jogadores usam: ./publicar-cliente.sh IP_DA_VPS"
	exit 1
fi

PORTA="$(grep -oP '^loginProtocolPort = \K[0-9]+' "$DIR/config.lua" 2> /dev/null || echo 7171)"

apt-get install -y -qq zip > /dev/null

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo ">> Montando o cliente apontado para $HOST..."
"$DIR/cliente/montar-cliente.sh" "$TMP/FolgaOt" "$HOST" "$PORTA"

echo ">> Compactando..."
(cd "$TMP" && zip -qr -9 FolgaOt.zip FolgaOt)
mkdir -p "$PASTA"
mv -f "$TMP/FolgaOt.zip" "$PASTA/FolgaOt.zip.novo"
mv -f "$PASTA/FolgaOt.zip.novo" "$PASTA/FolgaOt.zip"
cp "$TMP/FolgaOt/folgaot-versao.txt" "$PASTA/versao.txt"
echo "$HOST" > "$PASTA/host.txt"
echo "$PORTA" > "$PASTA/porta.txt"
chown -R www-data:www-data "$PASTA"

# a pagina "Baixar cliente" do tema (caso o site tenha sido instalado antes dela mudar)
if [ -d "$SITE/templates/folgaot/pages" ]; then
	cp "$DIR/site/templates/folgaot/pages/baixar.php" "$SITE/templates/folgaot/pages/"
	chown www-data:www-data "$SITE/templates/folgaot/pages/baixar.php"
fi

TAM="$(du -h "$PASTA/FolgaOt.zip" | cut -f1)"
echo
echo "=============================================="
echo " Cliente publicado ($TAM): /downloads/FolgaOt.zip"
echo " Pagina no site: Baixar cliente  (?subtopic=baixar)"
echo "=============================================="
