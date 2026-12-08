#!/usr/bin/env bash
# FolgaOt - liga a protecao do servidor na VPS (rode uma vez, como root):  cd /opt/helblazer && ./configurar-protecao.sh
#   - backup do banco todo dia as 05:17 (guarda 7 dias em /var/backups/folgaot);
#   - vigia: a cada minuto confere se o servidor esta vivo; se travar, reinicia; avisa quedas e voltas no Discord.
# Ver:       systemctl list-timers 'folgaot-*'   |   journalctl -u folgaot-vigia -u folgaot-backup
# Backup ja: tools/backup_banco.sh        Restaurar: tools/restaurar_banco.sh
# Desligar:  ./configurar-protecao.sh desligar
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SERVICO="${FOLGAOT_SERVICO:-helblazer}"
if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi

if [ "${1:-}" = "desligar" ]; then
	systemctl disable --now folgaot-backup.timer folgaot-vigia.timer 2> /dev/null || true
	echo "Backup automatico e vigia desligados (os backups guardados continuam em /var/backups/folgaot)."
	exit 0
fi

chmod +x "$DIR/tools/backup_banco.sh" "$DIR/tools/restaurar_banco.sh"

cat > /etc/systemd/system/folgaot-backup.service <<UNIT
[Unit]
Description=FolgaOt - backup do banco
After=mariadb.service mysql.service

[Service]
Type=oneshot
ExecStart=$DIR/tools/backup_banco.sh
UNIT
cat > /etc/systemd/system/folgaot-backup.timer <<UNIT
[Unit]
Description=FolgaOt - backup do banco todo dia

[Timer]
OnCalendar=*-*-* 05:17:00
Persistent=true

[Install]
WantedBy=timers.target
UNIT

cat > /etc/systemd/system/folgaot-vigia.service <<UNIT
[Unit]
Description=FolgaOt - vigia do servidor
After=mariadb.service mysql.service

[Service]
Type=oneshot
ExecStart=/usr/bin/python3 $DIR/tools/vigia_servidor.py $DIR $SERVICO
UNIT
cat > /etc/systemd/system/folgaot-vigia.timer <<UNIT
[Unit]
Description=FolgaOt - vigia do servidor a cada minuto

[Timer]
OnBootSec=2min
OnUnitActiveSec=1min

[Install]
WantedBy=timers.target
UNIT

systemctl daemon-reload
systemctl enable --now folgaot-backup.timer folgaot-vigia.timer > /dev/null

echo ">> Fazendo o primeiro backup agora..."
"$DIR/tools/backup_banco.sh"

echo
echo "Pronto!"
echo "  Backup:  todo dia as 05:17, os ultimos 7 em /var/backups/folgaot  (fazer agora: tools/backup_banco.sh)"
echo "  Vigia:   a cada minuto; avisa no Discord se o servidor cair, travar ou voltar (precisa do ./configurar-discord.sh)"
echo "  Restaurar um backup: tools/restaurar_banco.sh"
echo "  Ver: systemctl list-timers 'folgaot-*'"
