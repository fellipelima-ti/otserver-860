#!/usr/bin/env bash
# FolgaOt - liga o dominio ao site (nginx) e ativa o HTTPS (cadeado) com Let's Encrypt.
# Uso na VPS (depois do preparar-vps.sh), como root:
#   cd /opt/helblazer && ./configurar-dominio.sh folgaot.tech seu@email.com
#
# Antes, no painel onde voce comprou o dominio, crie dois registros DNS do tipo A
# apontando para o IP da VPS:   @  -> IP_DA_VPS     www -> IP_DA_VPS
# O certificado renova sozinho (o certbot instala um timer).
set -euo pipefail

# limpa o cache do MyAAC sem apagar as pastas dele (o site precisa delas)
limpar_cache_site() {
	find "$1/system/cache" -mindepth 1 -type f ! -name index.html ! -name .htaccess -delete 2> /dev/null || true
	mkdir -p "$1/system/cache/twig" "$1/system/cache/signatures" 2> /dev/null || true
	chown -R www-data:www-data "$1/system/cache" 2> /dev/null || true
}


DOMINIO="${1:-}"
EMAIL="${2:-}"
SITE_CONF="/etc/nginx/sites-available/folgaot"

if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root."
	exit 1
fi
if [ -z "$DOMINIO" ]; then
	echo "Uso: ./configurar-dominio.sh folgaot.tech [seu@email.com]"
	exit 1
fi
DOMINIO="${DOMINIO#https://}"; DOMINIO="${DOMINIO#http://}"; DOMINIO="${DOMINIO%%/*}"; DOMINIO="${DOMINIO#www.}"
if [ ! -f "$SITE_CONF" ]; then
	echo "O site ainda nao esta instalado. Rode antes: ./instalar-site.sh"
	exit 1
fi

echo ">> [1/3] Conferindo o DNS de $DOMINIO..."
IP="$(curl -4 -s --max-time 5 https://api.ipify.org || hostname -I | awk '{print $1}')"
FALTA=0
for h in "$DOMINIO" "www.$DOMINIO"; do
	R="$(getent ahostsv4 "$h" | awk 'NR==1 {print $1}')"
	if [ "$R" = "$IP" ]; then
		echo "   $h -> $R (ok)"
	else
		echo "   $h -> ${R:-nao encontrado} (deveria ser $IP)"
		FALTA=1
	fi
done
if [ "$FALTA" = "1" ]; then
	echo
	echo "O dominio ainda nao aponta para esta VPS. No painel do dominio crie:"
	echo "   tipo A, nome @,   valor $IP"
	echo "   tipo A, nome www, valor $IP"
	echo "Espere alguns minutos (as vezes ate algumas horas) e rode este script de novo."
	exit 1
fi

echo ">> [2/3] Colocando o dominio no nginx..."
sed -i -E "s/^\s*server_name .*;/\tserver_name $DOMINIO www.$DOMINIO;/" "$SITE_CONF"
nginx -t
systemctl reload nginx

echo ">> [3/3] Pedindo o certificado HTTPS (Let's Encrypt)..."
export DEBIAN_FRONTEND=noninteractive
apt-get install -y -qq certbot python3-certbot-nginx > /dev/null
if [ -n "$EMAIL" ]; then
	CONTA=(-m "$EMAIL")
else
	CONTA=(--register-unsafely-without-email)
fi
certbot --nginx --non-interactive --agree-tos "${CONTA[@]}" --keep-until-expiring --redirect -d "$DOMINIO" -d "www.$DOMINIO"
command -v ufw > /dev/null && ufw allow 443/tcp > /dev/null || true
# o MyAAC guarda o endereco do site (links e redirecionamentos)
LOCAL="/var/www/folgaot/config.local.php"
if [ -f "$LOCAL" ]; then
	sed -i -E "s|^\\$config\['site_url'\] = .*|\\$config['site_url'] = 'https://$DOMINIO';|" "$LOCAL"
	limpar_cache_site /var/www/folgaot
fi

echo
echo "=============================================="
echo " Site no ar: https://$DOMINIO"
echo " (http:// redireciona sozinho para https://)"
echo "=============================================="
