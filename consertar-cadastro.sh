#!/usr/bin/env bash
# FolgaOt - faz o cadastro do site funcionar mesmo com o e-mail quebrado e mostra o diagnostico.
# Uso na VPS, como root:  cd /opt/helblazer && ./consertar-cadastro.sh
#   - desliga a confirmacao por e-mail na criacao de conta (o jogador cria e ja entra);
#   - garante o ajuste do create.php (se o e-mail falhar, a conta nao e apagada);
#   - limpa o cache do site e mostra o fim do log de erros do PHP.
# Para ligar a confirmacao de novo, quando o e-mail funcionar: ./configurar-email.sh
set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SITE="/var/www/folgaot"
if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi
DB="$(grep -oP '^mysqlDatabase = "\K[^"]*' "$DIR/config.lua")"

echo "== 1) Confirmacao por e-mail na criacao de conta: DESLIGANDO =="
mysql "$DB" -e "DELETE FROM myaac_settings WHERE name = 'core' AND \`key\` = 'account_mail_verify';
INSERT INTO myaac_settings (name, \`key\`, value) VALUES ('core', 'account_mail_verify', 'false');"
# contas criadas enquanto o e-mail estava quebrado e que ficaram sem confirmar: libera o login
LIBERADAS="$(mysql "$DB" -N -e "SELECT COUNT(*) FROM accounts WHERE email_verified = 0;" 2> /dev/null || echo 0)"
mysql "$DB" -e "UPDATE accounts SET email_verified = 1 WHERE email_verified = 0;" 2> /dev/null || true
echo "   feito (contas que estavam esperando confirmacao e foram liberadas: $LIBERADAS)"

echo "== 2) Ajuste do create.php (conta nao e apagada se o e-mail falhar) =="
if grep -q "FolgaOt: e-mail falhou" "$SITE/system/pages/account/create.php" 2> /dev/null; then
	echo "   ja aplicado"
else
	echo "   ainda nao aplicado: rodando o instalar-site.sh..."
	"$DIR/instalar-site.sh" > /tmp/folgaot-instalar-site.log 2>&1 && echo "   instalar-site.sh ok" || echo "   instalar-site.sh deu erro: veja /tmp/folgaot-instalar-site.log"
	grep -q "FolgaOt: e-mail falhou" "$SITE/system/pages/account/create.php" && echo "   ajuste aplicado" || echo "   AVISO: o ajuste nao entrou"
fi

echo "== 3) Limpando o cache do site =="
find "$SITE/system/cache" -mindepth 1 -type f ! -name index.html ! -name .htaccess -delete 2> /dev/null || true
echo "   feito"

echo "== 4) Banco de dados e PHP =="
service mariadb status > /dev/null 2>&1 && echo "   MariaDB: ligado" || { echo "   MariaDB: DESLIGADO -> ligando"; service mariadb start > /dev/null 2>&1; }
PHPV="$(ls /etc/php | sort -V | tail -1)"
service "php$PHPV-fpm" status > /dev/null 2>&1 && echo "   PHP $PHPV: ligado" || { echo "   PHP $PHPV: DESLIGADO -> ligando"; service "php$PHPV-fpm" start > /dev/null 2>&1; }

echo "== 5) Ultimos erros do site (se aparecer algo aqui, mande para o suporte) =="
for f in "$SITE/system/logs/error.log" /var/log/nginx/error.log "/var/log/php$PHPV-fpm.log"; do
	if [ -f "$f" ]; then
		echo "   -- $f"
		tail -n 8 "$f" | sed 's/^/      /'
	fi
done

echo
echo "=============================================="
echo " Pronto: crie uma conta nova no site para testar."
echo " O e-mail de confirmacao fica desligado ate o Gmail funcionar"
echo " (senha de app nova + ./configurar-email.sh, que liga de novo)."
echo "=============================================="
