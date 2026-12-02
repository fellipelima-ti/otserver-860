#!/usr/bin/env bash
# FolgaOt - confere a configuracao de e-mail do site e manda um e-mail de teste.
# Uso na VPS, como root:  cd /opt/helblazer && ./testar-email.sh seu@email.com
DIR="$(cd "$(dirname "$0")" && pwd)"
SITE="/var/www/folgaot"
PARA="${1:-}"
cfg() { grep -oP "^$1 = \"\K[^\"]*" "$DIR/config.lua"; }
DB="$(cfg mysqlDatabase)"

echo "== Configuracao de e-mail do site =="
mysql "$DB" -N -e "SELECT \`key\`, IF(\`key\` = 'smtp_pass', IF(value = '', '(vazia!)', '(preenchida)'), value)
	FROM myaac_settings WHERE name = 'core' AND \`key\` IN ('mail_enabled','mail_address','mail_option','smtp_host','smtp_port','smtp_auth','smtp_user','smtp_pass','smtp_security','account_mail_verify')
	ORDER BY \`key\`" | sed 's/^/  /'
[ -z "$(mysql "$DB" -N -e "SELECT 1 FROM myaac_settings WHERE name='core' AND \`key\`='mail_enabled' AND value='true'")" ] && \
	echo "  >> O envio de e-mail esta DESLIGADO. Rode ./configurar-email.sh"

echo "== Ultimas confirmacoes de e-mail pedidas pelo site =="
mysql "$DB" -N -e "SELECT a.name, a.email, FROM_UNIXTIME(v.sent_at) FROM myaac_account_emails_verify v JOIN accounts a ON a.id = v.account_id ORDER BY v.sent_at DESC LIMIT 5" 2> /dev/null | sed 's/^/  /'

HOST="$(mysql "$DB" -N -e "SELECT value FROM myaac_settings WHERE name='core' AND \`key\`='smtp_host'")"
PORTA="$(mysql "$DB" -N -e "SELECT value FROM myaac_settings WHERE name='core' AND \`key\`='smtp_port'")"
if [ -n "$HOST" ] && [ -n "$PORTA" ]; then
	echo "== A VPS consegue falar com $HOST:$PORTA? =="
	if timeout 8 bash -c "echo > /dev/tcp/$HOST/$PORTA" 2> /dev/null; then
		echo "  sim (a conexao abre)"
	else
		echo "  NAO: a hospedagem pode estar bloqueando a porta $PORTA de saida (tente 465, ou fale com o suporte)"
	fi
fi

if [ -n "$PARA" ]; then
	# detalhe do erro do Gmail (log do SMTP) so durante o teste
	mysql "$DB" -e "DELETE FROM myaac_settings WHERE name='core' AND \`key\`='smtp_debug'; INSERT INTO myaac_settings (name, \`key\`, value) VALUES ('core','smtp_debug','true');"
	find "$SITE/system/cache" -mindepth 1 -type f ! -name index.html -delete 2> /dev/null
	echo "== Enviando e-mail de teste para $PARA =="
	echo "Teste de e-mail do FolgaOt. Se voce recebeu, o envio esta funcionando." | \
		sudo -u www-data php "$SITE/aac" email:send "$PARA" -s "FolgaOt - teste de e-mail" 2>&1 | tail -5 | sed 's/^/  /'
	mysql "$DB" -e "DELETE FROM myaac_settings WHERE name='core' AND \`key\`='smtp_debug';"
	find "$SITE/system/cache" -mindepth 1 -type f ! -name index.html -delete 2> /dev/null
	# o log detalhado tem as linhas que o servidor mandou (com usuario/senha codificados): tira do arquivo
	sed -i '/CLIENT -> SERVER/d' "$SITE/system/logs/mailer-error.log" 2> /dev/null || true
fi

echo "== Erros de e-mail registrados =="
for f in "$SITE/system/logs/mailer-error.log" "$SITE/system/logs/error.log"; do
	[ -f "$f" ] && { echo "  -- $f"; tail -n 30 "$f" | grep -v "CLIENT -> SERVER" | sed 's/^/  /'; }
done
echo "(Gmail: a senha tem que ser uma 'senha de app' de 16 letras; olhe tambem a caixa de spam.)"
