#!/usr/bin/env bash
# FolgaOt - liga os avisos no Discord (invasoes, Lua Vermelha, torneio da arena, servidor online).
# Uso na VPS, como root:  cd /opt/helblazer && ./configurar-discord.sh
# No Discord: Configuracoes do canal > Integracoes > Webhooks > Novo webhook > Copiar URL do webhook.
# A URL e digitada escondida e fica so em /etc/folgaot/discord_webhook (so o root le). Nao mande essa URL para ninguem.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi

if [ "${1:-}" = "desligar" ]; then
	systemctl disable --now folgaot-discord 2> /dev/null || true
	echo "Avisos no Discord desligados."
	exit 0
fi

echo "Cole a URL do webhook do Discord (ela nao aparece na tela) e aperte Enter:"
read -r -s URL
echo
case "$URL" in
	https://discord.com/api/webhooks/*|https://discordapp.com/api/webhooks/*|https://ptb.discord.com/api/webhooks/*|https://canary.discord.com/api/webhooks/*) ;;
	*) echo "Isso nao parece uma URL de webhook do Discord (comeca com https://discord.com/api/webhooks/). Nada foi mudado."; exit 1 ;;
esac

mkdir -p /etc/folgaot
chmod 700 /etc/folgaot
( umask 077; printf '%s\n' "$URL" > /etc/folgaot/discord_webhook )
unset URL

cat > /etc/systemd/system/folgaot-discord.service <<UNIT
[Unit]
Description=FolgaOt - avisos no Discord
After=network-online.target mysql.service mariadb.service

[Service]
ExecStart=/usr/bin/python3 $DIR/tools/discord_avisos.py $DIR
Restart=always
RestartSec=30

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now folgaot-discord > /dev/null
systemctl restart folgaot-discord

DB="$(grep -oP '^mysqlDatabase = "\K[^"]*' "$DIR/config.lua")"
mysql "$DB" -e "CREATE TABLE IF NOT EXISTS \`folgaot_avisos\` (\`id\` int NOT NULL AUTO_INCREMENT, \`quando\` int NOT NULL, \`texto\` varchar(500) NOT NULL, \`enviado\` tinyint NOT NULL DEFAULT 0, PRIMARY KEY (\`id\`), KEY (\`enviado\`)) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT INTO \`folgaot_avisos\` (\`quando\`, \`texto\`) VALUES (UNIX_TIMESTAMP(), ':white_check_mark: Avisos do FolgaOt ligados neste canal!');"

echo "Pronto! Em ate 15 segundos deve chegar uma mensagem de teste no canal do Discord."
echo "Ver o servico: systemctl status folgaot-discord   |   Desligar: ./configurar-discord.sh desligar"
