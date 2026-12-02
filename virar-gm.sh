#!/usr/bin/env bash
# FolgaOt - transforma um personagem (e a conta dele) em GM God, com acesso a todos os comandos.
# Uso (como root, na pasta do servidor):  ./virar-gm.sh "Nome Do Personagem"
# Pode estar logado: o servidor aplica no proximo login (a lista fica na tabela folgaot_equipe).
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
NOME="${1:-}"
if [ -z "$NOME" ]; then
	echo "Uso: ./virar-gm.sh \"Nome Do Personagem\""
	exit 1
fi
cfg() { grep -oP "^$1 = \"\K[^\"]*" "$DIR/config.lua"; }
DB="$(cfg mysqlDatabase)"; USER="$(cfg mysqlUser)"; PASS="$(cfg mysqlPass)"
sql() { MYSQL_PWD="$PASS" mysql -u "$USER" "$DB" -N -e "$1"; }
NOME_SQL="$(printf "%s" "$NOME" | sed -e 's/\\/\\\\/g' -e "s/'/''/g")"

LINHA="$(sql "SELECT p.id, p.group_id, a.type, a.name FROM players p JOIN accounts a ON a.id = p.account_id WHERE p.name = '$NOME_SQL'")"
if [ -z "$LINHA" ]; then
	echo "Nao existe personagem chamado '$NOME'. Personagens parecidos:"
	sql "SELECT name FROM players WHERE name LIKE '%$(printf "%s" "$NOME_SQL" | cut -c1-4)%' LIMIT 10" | sed 's/^/  /'
	exit 1
fi
read -r PID GRUPO TIPO CONTA <<< "$LINHA"
echo "Antes: personagem grupo $GRUPO, conta '$CONTA' tipo $TIPO (precisa ser 6 e 6)."

# lista da equipe: o servidor deixa o personagem como GM God toda vez que ele loga
sql "CREATE TABLE IF NOT EXISTS folgaot_equipe (name varchar(255) NOT NULL, PRIMARY KEY (name)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
sql "INSERT IGNORE INTO folgaot_equipe (name) VALUES ('$NOME_SQL')"

if [ -n "$(sql "SELECT player_id FROM players_online WHERE player_id = $PID" 2> /dev/null)" ]; then
	echo "Pronto: '$NOME' entrou na equipe. Ele esta logado agora: saia e entre de novo para virar GM God."
else
	sql "UPDATE players SET group_id = 6 WHERE id = $PID; UPDATE accounts SET type = 6 WHERE name = '$(printf "%s" "$CONTA" | sed "s/'/''/g")'"
	echo "Pronto: '$NOME' entrou na equipe e ja e GM God (grupo 6, conta '$CONTA' tipo 6)."
fi
echo "Entre no jogo e teste: /speed 2000, /kit, /vip $NOME, 30"
