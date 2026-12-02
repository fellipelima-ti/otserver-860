#!/usr/bin/env bash
# FolgaOt - mostra por que o site nao abre (rode como root na maquina do servidor):
#   cd /opt/helblazer && sudo ./diagnosticar-site.sh
SITE="/var/www/folgaot"

echo "== Servicos =="
for s in nginx $(ls /etc/init.d 2> /dev/null | grep -o 'php[0-9.]*-fpm' | head -1) mariadb helblazer; do
	if command -v systemctl > /dev/null && systemctl list-unit-files 2> /dev/null | grep -q "^$s"; then
		printf "  %-14s %s\n" "$s" "$(systemctl is-active "$s" 2> /dev/null)"
	else
		printf "  %-14s %s\n" "$s" "$(service "$s" status > /dev/null 2>&1 && echo active || echo parado)"
	fi
done

echo "== Resposta do site (aqui dentro) =="
for u in http://127.0.0.1/ https://127.0.0.1/; do
	printf "  %-24s " "$u"
	curl -sk -o /dev/null -w "%{http_code}\n" --max-time 10 "$u" || echo "sem resposta"
done

echo "== Firewall =="
command -v ufw > /dev/null && ufw status | sed 's/^/  /' | head -12

echo "== nginx =="
nginx -t 2>&1 | sed 's/^/  /'
ls /etc/nginx/sites-enabled/ | sed 's/^/  ativo: /'
grep -h "server_name\|listen" /etc/nginx/sites-enabled/* 2> /dev/null | sed 's/^/  /' | sort -u

echo "== Ultimos erros do nginx =="
tail -n 8 /var/log/nginx/error.log 2> /dev/null | sed 's/^/  /'

echo "== Ultimos erros do site (MyAAC/PHP) =="
for f in "$SITE/system/logs/error.log" "$SITE/system/logs/"*.log; do
	[ -f "$f" ] && { echo "  -- $f"; tail -n 8 "$f" | sed 's/^/  /'; }
done 2> /dev/null | head -30

echo "== Pagina inicial (comeco) =="
curl -sk --max-time 10 http://127.0.0.1/ | head -c 600 | sed 's/^/  /'
echo
