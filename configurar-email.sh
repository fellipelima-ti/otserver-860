#!/usr/bin/env bash
# FolgaOt - liga o envio de e-mail do site (confirmacao de conta e chave de recuperacao).
# Uso na VPS, como root (depois do instalar-site.sh e do assistente do site):
#   cd /opt/helblazer && ./configurar-email.sh
# Ele pergunta o e-mail e a senha de app (a senha e digitada escondida e fica so no banco do site).
#
# Gmail: use uma "senha de app" (Conta Google > Seguranca > Verificacao em duas etapas > Senhas de app).
#        A senha normal do Gmail NAO funciona.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SITE="/var/www/folgaot"
if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi
cfg() { grep -oP "^$1 = \"\K[^\"]*" "$DIR/config.lua"; }
DB="$(cfg mysqlDatabase)"
if [ -z "$(mysql -N -e "SHOW TABLES FROM \`$DB\` LIKE 'myaac_settings';" 2> /dev/null)" ]; then
	echo "O site ainda nao foi instalado (termine o assistente em /install e rode ./instalar-site.sh)."
	exit 1
fi
esc() { printf "%s" "$1" | sed -e 's/\\/\\\\/g' -e "s/'/''/g"; }

echo "Qual servico de e-mail voce vai usar para enviar?"
echo "  1) Gmail (smtp.gmail.com, precisa de senha de app)"
echo "  2) Outlook / Hotmail (smtp-mail.outlook.com)"
echo "  3) Outro (Brevo, Zoho, Hostinger...: voce informa o servidor SMTP)"
read -r -p "Opcao [1]: " OP
OP="${OP:-1}"
case "$OP" in
	1) HOST="smtp.gmail.com"; PORTA=587; SEG=2 ;;
	2) HOST="smtp-mail.outlook.com"; PORTA=587; SEG=2 ;;
	*)
		read -r -p "Servidor SMTP (ex.: smtp-relay.brevo.com): " HOST
		read -r -p "Porta [587]: " PORTA; PORTA="${PORTA:-587}"
		if [ "$PORTA" = "465" ]; then SEG=1; else SEG=2; fi ;;
esac
read -r -p "Seu e-mail completo (ex.: fulano@gmail.com): " USUARIO
read -r -p "E-mail que aparece como remetente [$USUARIO]: " REMETENTE
REMETENTE="${REMETENTE:-$USUARIO}"
read -r -s -p "Senha (de app) do e-mail (nao aparece enquanto digita): " SENHA
echo
if [ "$HOST" = "gmail" ] || [ "$HOST" = "gmail.com" ]; then HOST="smtp.gmail.com"; fi
# Gmail mostra a senha de app em 4 grupos ("abcd efgh ijkl mnop"): tira os espacos
if [ "$HOST" = "smtp.gmail.com" ]; then
	SENHA="$(printf '%s' "$SENHA" | tr -d '[:space:]')"
	if ! [[ "$SENHA" =~ ^[a-zA-Z]{16}$ ]]; then
		echo "A senha de app do Gmail tem 16 letras (sem numeros). A que voce digitou nao parece uma senha de app."
		echo "Gere uma em https://myaccount.google.com/apppasswords (precisa da verificacao em duas etapas ligada)."
		read -r -p "Usar essa senha mesmo assim? (s/N) " CONF
		if [ "${CONF:-n}" != "s" ]; then
			echo "Nada foi mudado; rode de novo com a senha de app."
			exit 1
		fi
	fi
fi
if [[ "$USUARIO" != *@* ]]; then
	echo "O usuario tem que ser o endereco de e-mail completo (ex.: fulano@gmail.com). Nada foi mudado; rode de novo."
	exit 1
fi
if ! [[ "$PORTA" =~ ^[0-9]+$ ]]; then
	echo "A porta tem que ser um numero (ex.: 587). Nada foi mudado; rode de novo."
	exit 1
fi
if [[ "$HOST" != *.* ]]; then
	echo "Servidor SMTP invalido: '$HOST' (ex.: smtp.gmail.com). Nada foi mudado; rode de novo."
	exit 1
fi
if [ -z "$HOST" ] || [ -z "$USUARIO" ] || [ -z "$SENHA" ]; then
	echo "Faltou servidor, usuario ou senha. Nada foi mudado."
	exit 1
fi

CHAVES="'mail_enabled','mail_address','mail_option','smtp_host','smtp_port','smtp_auth','smtp_user','smtp_pass','smtp_security','account_mail_verify','mail_send_when_generate_reckey'"
mysql "$DB" -e "DELETE FROM myaac_settings WHERE name = 'core' AND \`key\` IN ($CHAVES);
INSERT INTO myaac_settings (name, \`key\`, value) VALUES
('core', 'mail_enabled', 'true'),
('core', 'mail_address', '$(esc "$REMETENTE")'),
('core', 'mail_option', '1'),
('core', 'smtp_host', '$(esc "$HOST")'),
('core', 'smtp_port', '$(esc "$PORTA")'),
('core', 'smtp_auth', 'true'),
('core', 'smtp_user', '$(esc "$USUARIO")'),
('core', 'smtp_pass', '$(esc "$SENHA")'),
('core', 'smtp_security', '$SEG'),
('core', 'account_mail_verify', 'false'),
('core', 'mail_send_when_generate_reckey', 'true');"
unset SENHA

find "$SITE/system/cache" -mindepth 1 -type f ! -name index.html ! -name .htaccess -delete 2> /dev/null || true

# so liga a confirmacao de e-mail na criacao de conta se o envio funcionar
# (com a confirmacao ligada e o envio quebrado, o site nao deixa criar conta)
echo ">> Mandando um e-mail de teste para $REMETENTE..."
if echo "Teste de e-mail do FolgaOt: o envio esta funcionando." | \
	sudo -u www-data php "$SITE/aac" email:send "$REMETENTE" -s "FolgaOt - teste de e-mail" > /dev/null 2>&1; then
	mysql "$DB" -e "UPDATE myaac_settings SET value = 'true' WHERE name = 'core' AND \`key\` = 'account_mail_verify';"
	find "$SITE/system/cache" -mindepth 1 -type f ! -name index.html ! -name .htaccess -delete 2> /dev/null || true
	echo "   Funcionou! Confirmacao de e-mail na criacao de conta LIGADA."
else
	echo "   NAO conseguiu enviar. A confirmacao de e-mail ficou DESLIGADA (as contas continuam sendo criadas)."
	echo "   Veja o motivo com: ./testar-email.sh $REMETENTE"
	exit 1
fi

echo
echo "=============================================="
echo " E-mail do site ligado ($HOST, porta $PORTA)."
echo " Teste: crie uma conta nova no site com um e-mail seu."
echo "  - deve chegar o e-mail de confirmacao (olhe tambem o spam);"
echo "  - ao clicar no link, aparece e chega por e-mail a chave de recuperacao."
echo " Se nao chegar: veja $SITE/system/logs/mailer-error.log"
echo "=============================================="
