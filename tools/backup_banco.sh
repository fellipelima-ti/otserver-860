#!/usr/bin/env bash
# FolgaOt - backup do banco (contas, personagens, FolgaCoins, casas, guilds...) e do config.lua.
# Roda sozinho todo dia pelo timer folgaot-backup (configurar-protecao.sh). Na mao: sudo tools/backup_banco.sh
# Guarda em /var/backups/folgaot (so o root le) e mantem os ultimos $MANTER backups.
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
DESTINO="${FOLGAOT_BACKUP_DIR:-/var/backups/folgaot}"
MANTER="${FOLGAOT_BACKUP_MANTER:-7}"
DB="$(grep -oP '^mysqlDatabase = "\K[^"]*' "$DIR/config.lua")"

mkdir -p "$DESTINO"
chmod 700 "$DESTINO"
QUANDO="$(date +%Y%m%d-%H%M)"
ARQ="$DESTINO/folgaot-$QUANDO.sql.gz"

# --single-transaction: copia consistente sem parar o servidor
( umask 077
  mysqldump --single-transaction --quick --routines --events "$DB" | gzip -9 > "$ARQ.tmp"
  mv "$ARQ.tmp" "$ARQ"
  cp "$DIR/config.lua" "$DESTINO/config-$QUANDO.lua" )

# confere se o arquivo nao veio vazio/quebrado
if ! gzip -t "$ARQ" || [ "$(zcat "$ARQ" | grep -c 'CREATE TABLE')" -lt 10 ]; then
	echo "ERRO: o backup $ARQ parece quebrado." >&2
	mysql "$DB" -e "INSERT INTO \`folgaot_avisos\` (\`quando\`, \`texto\`) VALUES (UNIX_TIMESTAMP(), ':x: O backup do banco do FolgaOt falhou. Veja: journalctl -u folgaot-backup')" 2> /dev/null || true
	exit 1
fi

# apaga os antigos
ls -1t "$DESTINO"/folgaot-*.sql.gz 2> /dev/null | tail -n +$((MANTER + 1)) | xargs -r rm -f
ls -1t "$DESTINO"/config-*.lua 2> /dev/null | tail -n +$((MANTER + 1)) | xargs -r rm -f

echo "Backup feito: $ARQ ($(du -h "$ARQ" | cut -f1)). Guardados: $(ls -1 "$DESTINO"/folgaot-*.sql.gz | wc -l)."
