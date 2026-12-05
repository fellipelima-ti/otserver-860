#!/usr/bin/env bash
# FolgaOt - monta o OTClient completo (Windows) numa pasta, a partir do Ubuntu/WSL.
# Uso:  sudo ./cliente/montar-cliente.sh [PASTA] [IP] [PORTA]
#       PASTA padrao: /mnt/c/FolgaOt  (= C:\FolgaOt no Windows)
#       IP: IP do servidor que o cliente vai usar (padrao 127.0.0.1 = este PC).
#           Para um cliente de amigo: sudo ./cliente/montar-cliente.sh /mnt/c/FolgaOt-amigo SEU_IP_PUBLICO
#
# Faz tudo:
#  1) baixa o OTClient Redemption 4.2 para Windows (OpenGL)
#  2) baixa as pastas data, modules e mods da mesma versao (o .exe sozinho nao abre)
#  3) aplica o visual do FolgaOt (init.lua, mods/folgaot, fundo)
#  4) baixa o pacote de sprites estendido (com montarias) em data/things/860
# Pode rodar de novo para atualizar: o que for do FolgaOt e sobrescrito.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="${1:-/mnt/c/FolgaOt}"
SERVIDOR_IP="${2:-127.0.0.1}"
# aceita "https://folgaot.tech/" ou "IP " e deixa so o endereco
SERVIDOR_IP="$(printf '%s' "$SERVIDOR_IP" | sed -E 's#^[a-zA-Z]+://##; s#[/[:space:]].*$##; s#:[0-9]+$##')"
SERVIDOR_PORTA="${3:-7171}"   # porta de login (loginProtocolPort do config.lua)
VERSAO="4.2"
EXE_URL="https://github.com/mehah/otclient/releases/download/$VERSAO/otclient-windows-solution-opengl.zip"
SRC_URL="https://github.com/mehah/otclient"
SPRITES_URL="https://github.com/Brunowots/OTClient-V8-Realmap/raw/4bc6262c5e5f24b98638a317ad9f85b1d8977cf0/data/things/860.rar"
# Para usar um 860.rar ja baixado: FOLGAOT_SPRITES=/caminho/860.rar sudo -E ./cliente/montar-cliente.sh
# ou uma pasta com Tibia.dat/.spr/.otfi: FOLGAOT_SPRITES_DIR=/caminho sudo -E ./cliente/montar-cliente.sh

if [ "$(id -u)" -ne 0 ]; then
	echo "Rode com sudo: sudo ./cliente/montar-cliente.sh"
	exit 1
fi

echo ">> [1/5] Instalando ferramentas (unzip, git, extrator de .rar)..."
export DEBIAN_FRONTEND=noninteractive
apt-get install -y -qq unzip git curl libarchive-tools > /dev/null 2>&1 || {
	apt-get update -qq > /dev/null && apt-get install -y -qq unzip git curl libarchive-tools > /dev/null
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$DEST"

echo ">> [2/5] Baixando o OTClient $VERSAO (executavel para Windows)..."
curl -sSfL -o "$TMP/otc.zip" "$EXE_URL"
unzip -o -q "$TMP/otc.zip" 'otclient_gl_x64.exe' -d "$DEST"

echo ">> [3/5] Baixando as pastas data, modules e mods do OTClient $VERSAO..."
git clone -q --depth 1 -b "$VERSAO" "$SRC_URL" "$TMP/src" 2> /dev/null
for p in data modules mods init.lua; do
	cp -r "$TMP/src/$p" "$DEST/"
done

echo ">> [4/5] Aplicando o visual do FolgaOt..."
cp -r "$DIR/init.lua" "$DIR/mods" "$DIR/data" "$DIR/modules" "$DEST/"
sed -i "s/\[\"127\.0\.0\.1\"\] = {/[\"$SERVIDOR_IP\"] = {/" "$DEST/init.lua"
sed -i -E "s/port = [0-9]+,/port = $SERVIDOR_PORTA,/" "$DEST/init.lua"
echo "   cliente apontado para o servidor: $SERVIDOR_IP (porta $SERVIDOR_PORTA)"
# sem a vocacao Monk: tira as magias so de monk da lista de magias do cliente e o monk das outras
MAGIAS="$DEST/modules/gamelib/spells.lua"
if [ -f "$MAGIAS" ]; then
	sed -i -E '/vocations = \{ ?9, 10 ?\}/d; s/, ?9 ?, ?10 ?\}/}/' "$MAGIAS"
	echo "   magias de Monk removidas da lista do cliente"
fi

# Bot do cliente (painel Bot): config "FolgaOt" (o vBot completo) ja vem selecionada e o painel em portugues
BOT="$DEST/mods/game_bot"
if [ -d "$BOT/default_configs/vBot_4.8" ]; then
	# o vBot completo vira a config FolgaOt (sem apagar os arquivos do FolgaOt ja copiados, ex.: targetbot_configs)
	mkdir -p "$BOT/default_configs/FolgaOt"
	cp -rn "$BOT/default_configs/vBot_4.8/." "$BOT/default_configs/FolgaOt/"
	sed -i 's/config=""/config="FolgaOt"/; s/configList:setCurrentOption(settings\[index\].config)/configList:setCurrentOption(settings[index].config ~= "" and settings[index].config or "FolgaOt")/' "$BOT/bot.lua"
	sed -i 's/"Status: login to enable bot"/"Status: entre no jogo para ligar o bot"/; s/"Status: disabled\\nPress off button to enable"/"Status: desligado\\nClique em Off para ligar"/' "$BOT/bot.lua"
	sed -i "s/tr('Status: waiting')/tr('Status: aguardando')/; s/tr('Edit')/tr('Editar')/" "$BOT/bot.otui"
	# quem ja tem a config FolgaOt recebe os scripts novos sempre que o folgabot.lua mudar
	# (compara o arquivo do cliente com o copiado; as configuracoes salvas do jogador ficam)
	python3 - "$BOT/bot.lua" <<'PYBOT'
import sys
p = sys.argv[1]
s = open(p, encoding='latin-1').read()
if 'folgaotBotMudou' not in s:
	# so a primeira checagem (a de dentro, depois do makeDir, tem 12 espacos e tem que ficar como esta)
	velho = '\n        if not g_resources.directoryExists(targetDir) then\n'
	assert s.count(velho) == 1, 'bot.lua diferente do esperado'
	s = s.replace(velho, '\n        if not g_resources.directoryExists(targetDir) or (configName == "FolgaOt" and folgaotBotMudou(configName, targetDir)) then\n', 1)
	s = s.replace('function createDefaultConfigs()', '''-- FolgaOt: copia de novo a config FolgaOt quando o folgabot.lua do cliente mudou (as configuracoes salvas ficam)
function folgaotBotMudou(configName, targetDir)
    local novo = "default_configs/" .. configName .. "/vBot/folgabot.lua"
    local atual = targetDir .. "/vBot/folgabot.lua"
    if not g_resources.fileExists(novo) then
        return false
    end
    if not g_resources.fileExists(atual) then
        return true
    end
    return g_resources.readFileContents(novo) ~= g_resources.readFileContents(atual)
end

function createDefaultConfigs()''')
	open(p, 'w', encoding='latin-1').write(s)
PYBOT
	# O Assistente FolgaOt (mods/folgaot_assistente) faz cura, combate, suporte e cavebot no lugar do bot:
	# o bot continua no cliente (botao Bot), mas vem desligado e fechado; uma vez por personagem quem estava
	# com ele ligado tambem fica desligado (para os dois nao agirem ao mesmo tempo). Config FolgaOt ja selecionada.
	sed -i 's#^  configList:setCurrentOption(settings\[index\].config ~= "" and settings\[index\].config or "FolgaOt")#  if not settings[index].folgaot3 then settings[index].folgaot3 = true; settings[index].folgaot2 = true; settings[index].config = "FolgaOt"; settings[index].enabled = false; g_settings.setNode("bot", settings); scheduleEvent(function() if botWindow then botWindow:close() end if botButton then botButton:setOn(false) end end, 1000) end\n&#' "$BOT/bot.lua"
	grep -q "folgaot3" "$BOT/bot.lua" || echo "   AVISO: nao consegui ajustar o bot.lua"
	echo "   bot do cliente: desligado por padrao (o Assistente FolgaOt faz o trabalho)"
fi

echo ">> [5/5] Pacote de sprites estendido (com montarias, ~51 MB)..."
mkdir -p "$DEST/data/things/860"
if [ -f "$DEST/data/things/860/Tibia.spr" ] && [ "$(stat -c %s "$DEST/data/things/860/Tibia.spr")" -gt 200000000 ]; then
	echo "   ja instalado, mantendo."
else
	if [ -n "${FOLGAOT_SPRITES_DIR:-}" ] && [ -f "$FOLGAOT_SPRITES_DIR/Tibia.spr" ]; then
		mkdir -p "$TMP/860" && cp "$FOLGAOT_SPRITES_DIR"/Tibia.* "$TMP/860/"
	elif [ -n "${FOLGAOT_SPRITES:-}" ] && [ -f "$FOLGAOT_SPRITES" ]; then
		cp "$FOLGAOT_SPRITES" "$TMP/860.rar"
	else
		curl -sSfL -o "$TMP/860.rar" "$SPRITES_URL"
	fi
	[ -f "$TMP/860.rar" ] && bsdtar -xf "$TMP/860.rar" -C "$TMP"
	cp "$TMP/860/Tibia.dat" "$TMP/860/Tibia.spr" "$TMP/860/Tibia.otfi" "$DEST/data/things/860/"
fi
# itens com desenho proprio do FolgaOt (o servidor ja conhece esses ids no items.otb)
# mochila da LootFOC: item 37360 do cliente (57360 no servidor), com as marcacoes da jewelled backpack
python3 "$DIR/../tools/sprite_item_novo.py" "$DEST/data/things/860" "$DIR/folgaot_sprites/mochila_lootfoc.rgba" 5801 37360
# santuario de imbuement (25060): sem "usar com", para o clique abrir a janela direto (igual ao items.otb do servidor)
python3 "$DIR/../tools/ajustar_dat.py" "$DEST/data/things/860" multiuse 25060

VERSAO_FOLGAOT="$(git -c safe.directory='*' -C "$DIR/.." log -1 --format='%h %cd' --date=format:'%d/%m/%Y %H:%M' 2>/dev/null || echo '?')"
echo "$VERSAO_FOLGAOT" > "$DEST/folgaot-versao.txt"

echo
echo "=============================================="
echo " OTClient do FolgaOt pronto em: $DEST"
echo " Versao do FolgaOt no cliente: $VERSAO_FOLGAOT (arquivo folgaot-versao.txt)"
case "$DEST" in
	/mnt/c/*) echo " No Windows: abra C:$(echo "${DEST#/mnt/c}" | tr '/' '\\')\\otclient_gl_x64.exe" ;;
esac
echo " (o Ubuntu com o servidor precisa estar aberto)"
echo "=============================================="
