#!/usr/bin/env bash
# FolgaOt - instala o site MyAAC (criar conta e personagem, ranking, quem esta online, noticias)
# Uso (dentro da pasta do servidor, depois do install.sh):  sudo ./instalar-site.sh
# Depois abra http://localhost/install no navegador e siga o assistente.
set -euo pipefail

# limpa o cache do MyAAC sem apagar as pastas dele (o site precisa delas)
limpar_cache_site() {
	find "$1/system/cache" -mindepth 1 -type f ! -name index.html ! -name .htaccess -delete 2> /dev/null || true
	mkdir -p "$1/system/cache/twig" "$1/system/cache/signatures" 2> /dev/null || true
	chown -R www-data:www-data "$1/system/cache" 2> /dev/null || true
}


DIR="$(cd "$(dirname "$0")" && pwd)"
SITE="/var/www/folgaot"
VERSAO="1.9.7"
USUARIO_OT="otserver"

if [ "$(id -u)" -ne 0 ]; then
	echo "Rode como root: sudo ./instalar-site.sh"
	exit 1
fi
if [ ! -f "$DIR/config.lua" ]; then
	echo "Rode o ./install.sh antes (o site usa o banco e o config.lua do servidor)."
	exit 1
fi

echo ">> [1/5] Instalando nginx e PHP..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq nginx php-fpm php-mysql php-xml php-gd php-zip php-curl php-mbstring php-bcmath unzip curl
PHPV="$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')"

echo ">> [2/5] Baixando o MyAAC $VERSAO..."
if [ ! -f "$SITE/index.php" ]; then
	TMP="$(mktemp -d)"
	curl -sSfL -o "$TMP/myaac.zip" "https://github.com/slawkens/myaac/releases/download/v$VERSAO/myaac-$VERSAO.zip"
	unzip -q "$TMP/myaac.zip" -d "$TMP"
	mkdir -p "$(dirname "$SITE")"
	mv "$TMP/myaac-$VERSAO" "$SITE"
	rm -rf "$TMP"
else
	echo "   $SITE ja existe, mantendo."
fi

# O assistente de instalacao so aceita IPs listados em install/ip.txt.
# Libera o proprio PC e, no WSL, o IP do Windows (gateway).
if [ -d "$SITE/install" ]; then
	{
		echo "127.0.0.1"
		echo "::1"
		ip route 2>/dev/null | awk '/^default/ {print $3}'
		# numa VPS: o IP de quem esta conectado pelo SSH (o seu PC)
		[ -n "${SSH_CLIENT:-}" ] && echo "${SSH_CLIENT%% *}"
		true
	} | sort -u > "$SITE/install/ip.txt"
fi
# Tema do FolgaOt (site/templates/folgaot). Botoes e icones genericos vem do tema kathrine.
mkdir -p "$SITE/templates/folgaot"
cp -r --update=none "$SITE/templates/kathrine/images" "$SITE/templates/folgaot/" 2> /dev/null || cp -rn "$SITE/templates/kathrine/images" "$SITE/templates/folgaot/"
cp -r "$DIR/site/templates/folgaot/." "$SITE/templates/folgaot/"
# pagina Monstros e loot: dados e imagens gerados por tools/gerar_bestiario.py
if [ -d "$DIR/site/bestiario" ]; then
	rm -rf "$SITE/folgaot-bestiario"
	cp -r "$DIR/site/bestiario" "$SITE/folgaot-bestiario"
fi
# pagina Itens: dados e imagens gerados por tools/gerar_itens.py
if [ -d "$DIR/site/itens" ]; then
	rm -rf "$SITE/folgaot-itens"
	cp -r "$DIR/site/itens" "$SITE/folgaot-itens"
	chown -R www-data:www-data "$SITE/folgaot-itens" 2> /dev/null || true
fi
# pagina Mercado: nomes e imagens gerados por tools/gerar_mercado.py
if [ -d "$DIR/site/mercado" ]; then
	rm -rf "$SITE/folgaot-mercado"
	cp -r "$DIR/site/mercado" "$SITE/folgaot-mercado"
	chown -R www-data:www-data "$SITE/folgaot-mercado" 2> /dev/null || true
fi
# pagina Magias: dados, icones e animacoes gerados por tools/gerar_magias.py
if [ -d "$DIR/site/magias" ]; then
	rm -rf "$SITE/folgaot-magias"
	cp -r "$DIR/site/magias" "$SITE/folgaot-magias"
	chown -R www-data:www-data "$SITE/folgaot-magias" 2> /dev/null || true
fi
# plugin da chave de recuperacao (32 caracteres, gerada ao confirmar o e-mail) e e-mails em portugues
cp -r "$DIR/site/plugins/." "$SITE/plugins/"
cp "$DIR/site/mail/"*.twig "$SITE/system/templates/"
sed -i "s#success('You have now verified your e-mail, this will increase the security of your account. Thank you for doing this. You can now <a href=' . getLink('account/manage') . '>log in</a>.');#success('E-mail confirmado! Obrigado. Agora você pode <a href=' . getLink('account/manage') . '>entrar na sua conta</a>.');#" "$SITE/system/pages/account/confirm-email.php" 2> /dev/null || true
sed -i "s#Agora voce pode <a href#Agora você pode <a href#" "$SITE/system/pages/account/confirm-email.php" 2> /dev/null || true
# criar conta: se o e-mail de confirmacao falhar (SMTP fora do ar, senha de app trocada...), o MyAAC apagava a conta
# recem-criada e mostrava erro. Agora a conta fica criada e ja confirmada, para o jogador nao perder o cadastro.
python3 - "$SITE/system/pages/account/create.php" <<'PYCONTA' || echo "   AVISO: nao consegui ajustar a criacao de conta (system/pages/account/create.php)"
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
if 'FolgaOt: e-mail falhou' not in s:
	velho = """				error('An error occurred while sending email! Account not created. Try again. For Admin: More info can be found in system/logs/mailer-error.log');
				$new_account->delete();

				return;"""
	novo = """				// FolgaOt: e-mail falhou - a conta fica criada e ja confirmada (antes o MyAAC apagava a conta)
				AccountEmailVerify::where('account_id', $new_account->getId())->delete();
				$contaFolga = \\MyAAC\\Models\\Account::find($new_account->getId());
				if ($contaFolga) {
					$contaFolga->email_verified = 1;
					$contaFolga->save();
				}
				log_append('mailer-error.log', 'FolgaOt: e-mail de confirmacao nao enviado para ' . $email . ' (conta criada assim mesmo)');
				warning('Sua conta foi criada! Não conseguimos enviar o e-mail de confirmação agora, mas você já pode entrar e jogar.');
				$twig->display('success.html.twig', array(
					'title' => 'Conta criada',
					'description' => 'Sua conta é <b>' . $tmp_account . '</b>. Guarde o nome da conta e a senha num lugar seguro e nunca passe para ninguém.',
					'custom_buttons' => setting('core.account_create_character_create') ? '' : null
				));"""
	if velho in s:
		s = s.replace(velho, novo)
		open(p, 'w', encoding='utf-8').write(s)
PYCONTA
# textos de "conta criada" e "personagem criado" em portugues e com o nome do servidor (o MyAAC dizia "See you in Tibia!")
python3 - "$SITE/system/pages/account/create.php" "$SITE/system/src/CreateCharacter.php" <<'PYTEXTOS' || echo "   AVISO: nao consegui traduzir os textos de conta criada"
import sys
trocas = {
	sys.argv[1]: [
		("""			echo 'Your account';
			if(setting('core.account_create_character_create')) {
				echo ' and character have';
			}
			else {
				echo ' has';
			}

			echo ' been created.';
			if(!setting('core.account_create_character_create')) {
				echo ' Now you can login and create your first character.';
			}

			echo ' See you in Tibia!<br/><br/>';""",
		"""			if(setting('core.account_create_character_create')) {
				echo 'Sua conta e o seu personagem foram criados.';
			}
			else {
				echo 'Sua conta foi criada. Agora entre e crie o seu primeiro personagem.';
			}
			echo ' Nos vemos no ' . configLua('serverName') . '!<br/><br/>';"""),
		("echo 'Your account has been created.<br/><br/>';", "echo 'Sua conta foi criada.<br/><br/>';"),
		("$title = 'Create Account';", "$title = 'Criar conta';"),
		('warning("Before you can login - you need to verify your E-Mail. The verification link has been sent to $email. If the message is not coming - remember to check the SPAM folder.");',
		 'warning("Antes de entrar, confirme o seu e-mail: mandamos o link de confirmação para $email. Se não chegar, olhe a caixa de spam.");'),
		("'title' => 'Account Created',", "'title' => 'Conta criada',"),
		("""'Your account ' . $account_type . ' is <b>' . $tmp_account . '</b><br/>You will need the account ' . $account_type . ' and your password to play on ' . configLua('serverName') . '.
						Please keep your account ' . $account_type . ' and password in a safe place and
						never give your account ' . $account_type . ' or password to anybody.',""",
		 """'Sua conta é <b>' . $tmp_account . '</b>.<br/>Você vai precisar do nome da conta e da senha para jogar no ' . configLua('serverName') . '.
						Guarde os dois num lugar seguro e nunca passe para ninguém.',"""),
	],
	sys.argv[2]: [
		("""			'title' => 'Character Created',
			'description' => 'The character <b>' . $name . '</b> has been created.<br/>
					Please select the outfit when you log in for the first time.<br/><br/>
					<b>See you on ' . configLua('serverName') . '!</b>'""",
		 """			'title' => 'Personagem criado',
			'description' => 'O personagem <b>' . $name . '</b> foi criado.<br/>
					Escolha a roupa dele quando entrar no jogo pela primeira vez.<br/><br/>
					<b>Nos vemos no ' . configLua('serverName') . '!</b>'"""),
	],
}
for arq, lista in trocas.items():
	try:
		s = open(arq, encoding='utf-8').read()
	except OSError:
		continue
	novo = s
	for velho, bom in lista:
		novo = novo.replace(velho, bom)
	if novo != s:
		open(arq, 'w', encoding='utf-8').write(novo)
PYTEXTOS
# icone do site (aba do navegador): a moeda do FolgaOt no lugar do "M" do MyAAC
cp "$DIR/site/icone/favicon.png" "$SITE/images/favicon.png"
cp "$DIR/site/icone/favicon.png" "$SITE/images/folgaot-icone.png"
cp "$DIR/site/icone/favicon.ico" "$DIR/site/icone/apple-touch-icon.png" "$SITE/"
chown -R www-data:www-data "$SITE"

echo ">> [3/5] Liberando o site para ler o config.lua do servidor..."
if id "$USUARIO_OT" > /dev/null 2>&1; then
	usermod -aG "$USUARIO_OT" www-data
	chgrp "$USUARIO_OT" "$DIR/config.lua"
fi
chmod 640 "$DIR/config.lua"
# O MyAAC nao entende "= nil" no config.lua. Sem a linha o valor e o mesmo (nil).
sed -i 's/^experienceStages = nil$/-- experienceStages = nil  (comentado: o site MyAAC nao entende "nil"; sem a linha, vale nil)/' "$DIR/config.lua"
chmod o+x "$DIR"

echo ">> [4/5] Configurando o nginx..."
# Se o dominio com HTTPS ja foi configurado (certbot), mantem a configuracao: reescrever apagaria o HTTPS.
if grep -q "managed by Certbot" /etc/nginx/sites-available/folgaot 2> /dev/null; then
	echo "   nginx com HTTPS (dominio) ja configurado, mantendo."
else
	cat > /etc/nginx/sites-available/folgaot <<EOF
	server {
		listen 80 default_server;
		root $SITE;
		index index.php;
		server_name _;
		client_max_body_size 10M;

		# arquivos do cliente para a atualizacao automatica (publicar-cliente.sh): passam antes das regras abaixo
		location ^~ /cliente_atual/ { try_files \$uri =404; }

		# protege logs, cache e configuracoes do MyAAC
		location ~ /system { deny all; }
		location ~ \.(ht|md|json|dist|sql)$ { deny all; }
		location ~ /\.git { deny all; }

		location / {
			try_files \$uri \$uri/ /index.php?\$query_string;
		}

		location ~ \.php$ {
			include snippets/fastcgi-php.conf;
			fastcgi_read_timeout 240;
			fastcgi_pass unix:/run/php/php$PHPV-fpm.sock;
		}
	}
EOF
fi
ln -sf /etc/nginx/sites-available/folgaot /etc/nginx/sites-enabled/folgaot
rm -f /etc/nginx/sites-enabled/default
nginx -t

echo ">> [5/5] Ligando o site..."
systemctl enable "php$PHPV-fpm" nginx > /dev/null 2>&1 || true
systemctl restart "php$PHPV-fpm"
systemctl restart nginx
if command -v ufw > /dev/null 2>&1 && ufw status | grep -q "Status: active"; then
	ufw allow 80/tcp > /dev/null
fi

DB_PASS="$(grep -oP '^mysqlPass = "\K[^"]*' "$DIR/config.lua")"

# So o tema do FolgaOt: fixa o tema e tira a opcao de trocar (depois do assistente do MyAAC ter criado as tabelas)
DB_NOME="$(grep -oP '^mysqlDatabase = "\K[^"]*' "$DIR/config.lua")"
rm -rf "$SITE/templates/tibiacom"
if [ -n "$(mysql -N -e "SHOW TABLES FROM \`$DB_NOME\` LIKE 'myaac_settings';" 2> /dev/null)" ]; then
	mysql "$DB_NOME" -e "DELETE FROM myaac_settings WHERE name = 'core' AND \`key\` IN ('template', 'template_allow_change', 'date_timezone', 'online_datacenter', 'account_countries_most_popular', 'meta_favicon', 'meta_og_image');
INSERT INTO myaac_settings (name, \`key\`, value) VALUES ('core', 'template', 'folgaot'), ('core', 'template_allow_change', 'false'),
('core', 'date_timezone', 'America/Sao_Paulo'), ('core', 'online_datacenter', 'Brasil - Sao Paulo'), ('core', 'account_countries_most_popular', 'br,pt,us'),
('core', 'meta_favicon', '/images/folgaot-icone.png'), ('core', 'meta_og_image', '/images/folgaot-icone.png');"
	# menu Biblioteca: "Monstros" do MyAAC vira a nossa pagina Monstros e loot
	mysql "$DB_NOME" -e "UPDATE myaac_menu SET name = 'Monstros e loot', link = 'bestiario' WHERE template = 'folgaot' AND link = 'monsters';"
	# menu Biblioteca: "Magias" do MyAAC vira a nossa pagina Magias (com icones e animacoes)
	mysql "$DB_NOME" -e "UPDATE myaac_menu SET name = 'Magias', link = 'magias' WHERE template = 'folgaot' AND link = 'spells';"
	# nomes do menu com acento (os menus ficam no banco desde a primeira instalacao)
	mysql "$DB_NOME" -e "UPDATE myaac_menu SET name = CASE link
		WHEN 'news' THEN 'Notícias' WHEN 'news/archive' THEN 'Arquivo de notícias' WHEN 'change-log' THEN 'Mudanças'
		WHEN 'online' THEN 'Quem está online' WHEN 'last-kills' THEN 'Últimas mortes' WHEN 'ots-info' THEN 'Informações do servidor'
		WHEN 'exp-stages' THEN 'Estágios de experiência' WHEN 'exp-table' THEN 'Tabela de experiência' ELSE name END
		WHERE template = 'folgaot';"
	# menu Biblioteca: pagina Itens (logo depois de Monstros e loot)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'itens'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Itens', 'itens', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'bestiario' LIMIT 1;"
	fi
	# menu Conta: pagina Confirmar conta (plugin folgaot-conta)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'confirmar'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Confirmar conta', 'confirmar', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'account/lost' LIMIT 1;"
	fi
	# menu Conta: pagina Suporte (tickets, os mesmos do jogo)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'suporte'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Suporte', 'suporte', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'account/manage' LIMIT 1;"
	fi
	# menu Comunidade: Leilao de casas (depois de Casas) e Guerras de guild (depois de Guilds)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'leilao'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Leilão de casas', 'leilao', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'houses' LIMIT 1;"
	fi
	# menu Comunidade: Rankings do FolgaOt (depois do Ranking)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'rankings'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Rankings do FolgaOt', 'rankings', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'highscores' LIMIT 1;"
	fi
	# menu FolgaOt: Hunts (depois de Bosses)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'hunts'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Guia de hunts', 'hunts', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'bosses' LIMIT 1;"
	fi
	# menu FolgaOt: Soul War (depois de Bosses)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'soulwar'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Soul War', 'soulwar', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'bosses' LIMIT 1;"
	fi
	# menu FolgaOt: Eventos (depois de Bosses)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'eventos'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Eventos', 'eventos', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'bosses' LIMIT 1;"
	fi
	# menu Comunidade: Mercado (depois do Leilao de casas)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'mercado'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Mercado', 'mercado', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'leilao' LIMIT 1;"
	fi
	# menu Comunidade: Bazar de personagens (depois do Leilao de casas)
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'bazar'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Bazar de personagens', 'bazar', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'leilao' LIMIT 1;"
	fi
	if [ -z "$(mysql "$DB_NOME" -N -e "SELECT id FROM myaac_menu WHERE template = 'folgaot' AND link = 'guerras'")" ]; then
		mysql "$DB_NOME" -e "INSERT INTO myaac_menu (template, name, link, blank, color, category, ordering, enabled)
			SELECT 'folgaot', 'Guerras de guild', 'guerras', 0, '', category, ordering, 1 FROM myaac_menu WHERE template = 'folgaot' AND link = 'guilds' LIMIT 1;"
	fi
	# troca as noticias de exemplo do MyAAC (so se ainda forem as de exemplo)
	mysql "$DB_NOME" -e "UPDATE myaac_news SET title = 'Bem-vindo ao FolgaOt!', body = '<p>O FolgaOt está no ar! Crie sua conta, baixe o cliente na página <b>Baixar cliente</b> e venha jogar.</p><p>Veja os sistemas exclusivos, os bosses e a VIP no menu <b>FolgaOt</b>.</p>' WHERE type = 1 AND body LIKE '%MyAAC is just READY%';
DELETE FROM myaac_news WHERE type = 2 AND body LIKE '%my-aac.org%';"
	limpar_cache_site "$SITE"
	echo "   Tema do site: so o FolgaOt (sem escolher tema); fuso e local do servidor: Brasil."
	SITE_PRONTO=1
fi
echo
echo "=============================================="
if [ "${SITE_PRONTO:-0}" = "1" ]; then
	echo " Site atualizado!"
fi
echo " Site instalado! Se ainda nao terminou, termine no navegador:"
if [ -n "${SSH_CLIENT:-}" ]; then
	echo "   http://$(curl -4 -s --max-time 5 https://api.ipify.org || hostname -I | awk '{print $1}')/install"
else
	echo "   http://localhost/install"
fi
echo
echo " No passo de configuracao, use:"
echo "   Server path:  $DIR"
echo "   Client:       8.60"
echo "   (o banco e lido sozinho do config.lua; a senha e: $DB_PASS)"
echo " Depois do assistente, rode ./instalar-site.sh de novo: ele fixa o tema do FolgaOt."
echo "=============================================="
