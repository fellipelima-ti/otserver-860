#!/usr/bin/env bash
# FolgaOt - volta o banco para um backup.  Uso (root):  tools/restaurar_banco.sh            (lista os backups)
#                                                       tools/restaurar_banco.sh <arquivo>  (restaura)
# Para o servidor, faz um backup de seguranca do estado atual, restaura e liga o servidor de novo.
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
DESTINO="${FOLGAOT_BACKUP_DIR:-/var/backups/folgaot}"
SERVICO="${FOLGAOT_SERVICO:-helblazer}"
DB="$(grep -oP '^mysqlDatabase = "\K[^"]*' "$DIR/config.lua")"

if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi

if [ -z "${1:-}" ]; then
	echo "Backups em $DESTINO (mais novo primeiro):"
	ls -1t "$DESTINO"/folgaot-*.sql.gz 2> /dev/null | while read -r f; do
		echo "  $(basename "$f")  ($(du -h "$f" | cut -f1))"
	done
	echo
	echo "Para restaurar: $0 <nome do arquivo>"
	exit 0
fi

ARQ="$1"
[ -f "$ARQ" ] || ARQ="$DESTINO/$1"
if [ ! -f "$ARQ" ] || ! gzip -t "$ARQ"; then
	echo "Arquivo de backup nao encontrado ou quebrado: $1"
	exit 1
fi

echo "ATENCAO: o banco '$DB' vai voltar para $(basename "$ARQ")."
echo "Tudo o que aconteceu depois desse backup sera perdido (o estado atual fica guardado antes)."
read -r -p "Digite SIM para continuar: " OK
[ "$OK" = "SIM" ] || { echo "Cancelado."; exit 1; }

echo ">> Parando o servidor..."
systemctl stop "$SERVICO"
echo ">> Guardando o estado atual (antes-de-restaurar)..."
( umask 077; mysqldump --single-transaction --quick "$DB" | gzip > "$DESTINO/antes-de-restaurar-$(date +%Y%m%d-%H%M).sql.gz" )
echo ">> Restaurando..."
zcat "$ARQ" | mysql "$DB"
echo ">> Ligando o servidor..."
systemctl start "$SERVICO"
echo "Pronto. Banco restaurado de $(basename "$ARQ")."
