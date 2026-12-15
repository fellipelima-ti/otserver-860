-- FolgaOt: visual do cliente
-- 1) Na primeira vez, liga as opcoes graficas bonitas (o jogador pode mudar depois em Options).
-- 2) Esconde o que nao usamos: painel de baixo (boosted/eventos de servidor web) e links de Discord/YouTube.
--    Login no centro da tela.
-- 3) Nome FolgaOt no titulo da janela.
-- 4) Montarias (desenhos dos graficos do Tibia 15 em data/things/1525).

local VERSAO_GRAFICOS = 1 -- aumente para aplicar os padroes de novo em todos os jogadores

local GRAFICOS = {
	enableLights = true,         -- luzes dinamicas (tochas, magias, dia e noite)
	ambientLight = 0,            -- noite escura de verdade (0 = respeita a luz do servidor)
	antialiasingMode = 2,        -- "Smooth Retro": suaviza sem borrar os sprites
	shadowFloorIntensity = 40,   -- sombra dos andares de cima
	optimizeFps = true,
	vsync = true,
}

local function aplicarGraficos()
	if g_settings.getNumber('folgaot_graficos', 0) >= VERSAO_GRAFICOS then
		return
	end
	local opcoes = modules.client_options
	if not opcoes or not opcoes.setOption then
		return
	end
	for chave, valor in pairs(GRAFICOS) do
		pcall(opcoes.setOption, chave, valor, true)
	end
	g_settings.set('folgaot_graficos', VERSAO_GRAFICOS)
	g_settings.save()
end

local function limparInterface()
	local menu = modules.client_bottommenu
	if menu and menu.hide then
		pcall(menu.hide)
		menu.show = function() end -- nao reaparece ao deslogar
	end
	for _, id in ipairs({'topLeftDiscord', 'topLeftYoutube', 'topLeftOnlinePlayers'}) do
		local w = rootWidget:recursiveGetChildById(id)
		if w then
			w:hide()
		end
	end
end

-- Janela de login no centro da tela, com o titulo FolgaOt
local function ajustarLogin()
	local janela = rootWidget:recursiveGetChildById('enterGame')
	if not janela then
		return
	end
	janela:breakAnchors()
	janela:addAnchor(AnchorHorizontalCenter, 'parent', AnchorHorizontalCenter)
	janela:addAnchor(AnchorVerticalCenter, 'parent', AnchorVerticalCenter)
	janela:setText('FolgaOt')
end

-- Montarias: o servidor so manda montaria para quem se identifica como FolgaOt (CLIENTOS_FOLGAOT = 20)
-- e o OTClient precisa do recurso GamePlayerMounts ligado no 8.60.
local CLIENTOS_FOLGAOT = 20
-- com os graficos do Tibia 15 (data/things/1525) o cliente se identifica como 21 e recebe os efeitos do Tibia atual em 2 bytes
local CLIENTOS_FOLGAOT15 = 21
local function temGraficos15()
	return g_resources.fileExists('/data/things/1525/catalog-content.json')
end

local function ligarMontarias(versao)
	if versao and versao > 0 and versao < 870 then
		g_game.enableFeature(GamePlayerMounts)
		if temGraficos15() then
			g_game.enableFeature(GameMagicEffectU16)
		end
	end
end

-- Vocacao: o protocolo 8.60 nao manda a vocacao; o servidor manda pelo opcode 210 (data/scripts/helblazer/vocacao_cliente.lua).
-- Sem isso a barra de atalhos achava que o jogador nao tinha vocacao e mostrava todas as magias apagadas.
local OPCODE_VOCACAO = 210
-- recarga das magias em % da do Tibia (o servidor manda no opcode 214: recargaMagiasPorcento do config.lua)
local OPCODE_RECARGA = 214
FolgaOtRecargaPorcento = 100
local function receberRecarga(protocol, opcode, buffer)
	FolgaOtRecargaPorcento = tonumber(buffer) or 100
end
FolgaOtVocacao = 0
local getVocacaoOriginal

local function receberVocacao(protocol, opcode, buffer)
	FolgaOtVocacao = tonumber(buffer) or 0
	local player = g_game.getLocalPlayer()
	if player then
		signalcall(player.onVocationChange, player, FolgaOtVocacao, 0)
	end
end

local function trocarGetVocation()
	if getVocacaoOriginal or not LocalPlayer or not LocalPlayer.getVocation then
		return
	end
	getVocacaoOriginal = LocalPlayer.getVocation
	LocalPlayer.getVocation = function(self)
		local v = getVocacaoOriginal(self)
		if (not v or v == 0) and FolgaOtVocacao > 0 then
			return FolgaOtVocacao
		end
		return v
	end
end

local function zerarVocacao()
	FolgaOtVocacao = 0
end

-- Cooldown das magias na barra de atalhos: o protocolo 8.60 nao manda o cooldown das magias (so do 8.70 em diante).
-- Quando a magia sai de verdade, o servidor repete as palavras do jogador no chat; ai o cliente liga o cooldown da
-- magia e do grupo dela (os tempos vem da lista de magias do cliente, a mesma do Tibia atual).
local function cooldownDaFala(name, level, mode, text, channelId, pos)
	local player = g_game.getLocalPlayer()
	if not player or name ~= player:getName() or not text or not Spells or not Spells.getSpellDataByParamWords then
		return
	end
	if mode ~= MessageModes.Say and mode ~= MessageModes.Spell and mode ~= MessageModes.MonsterSay then
		return
	end
	local ok, spell = pcall(Spells.getSpellDataByParamWords, text:lower())
	if not ok or not spell or not spell.id then
		return
	end
	if spell.exhaustion and spell.exhaustion > 0 then
		signalcall(g_game.onSpellCooldown, spell.id, math.floor(spell.exhaustion * FolgaOtRecargaPorcento / 100))
	end
	for grupo, tempo in pairs(spell.group or {}) do
		if tempo and tempo > 0 then
			signalcall(g_game.onSpellGroupCooldown, grupo, tempo)
		end
	end
end

-- As 8 magias do FolgaOt (data/scripts/spells/folgaot.lua) nao estao na lista de magias do cliente. A lista fica como
-- esta (a janela de magias quebra se mudar), mas as buscas por palavras/id passam a conhece-las: assim o atalho com
-- o texto da magia mostra o cooldown dela.
local MAGIAS_FOLGAOT = {
	{400, "Golpe da Lua Vermelha", "exori lua", 6000, 1, {4, 8}},
	{401, "Grito do Guerreiro", "utito folga", 30000, 3, {4, 8}},
	{402, "Chuva de Flechas", "exevo flecha", 8000, 1, {3, 7}},
	{403, "Luz Divina", "exura folga", 10000, 2, {3, 7}},
	{404, "Tempestade Eletrica", "exevo folga vis", 30000, 1, {1, 5}},
	{405, "Explosao Rubra", "exori folga flam", 4000, 1, {1, 5}},
	{406, "Raizes da Terra", "exevo folga tera", 30000, 1, {2, 6}},
	{407, "Bencao da Floresta", "exura gran folga", 10000, 2, {2, 6}},
}
local magiaPorPalavras, magiaPorId = {}, {}
for _, m in ipairs(MAGIAS_FOLGAOT) do
	local d = {id = m[1], name = m[2], words = m[3], type = 'Instant', level = 450, mana = 0, soul = 0, maglevel = 0,
		icon = '', clientId = 0, group = {[m[5]] = 2000}, needTarget = false, parameter = false, range = -1,
		exhaustion = m[4], premium = false, vocations = m[6], special = false, source = 0}
	magiaPorPalavras[m[3]] = d
	magiaPorId[m[1]] = d
end
local buscasOriginais
local function adicionarMagias()
	if not Spells or buscasOriginais then
		return
	end
	buscasOriginais = {Spells.getSpellDataByParamWords, Spells.getSpellDataByWords, Spells.getSpellDataById}
	Spells.getSpellDataByParamWords = function(words, ...)
		local m = words and magiaPorPalavras[words:lower():match("^%s*(.-)%s*$")]
		if m then
			return m, nil
		end
		return buscasOriginais[1](words, ...)
	end
	Spells.getSpellDataByWords = function(words, ...)
		return (words and magiaPorPalavras[words:lower()]) or buscasOriginais[2](words, ...)
	end
	Spells.getSpellDataById = function(id, ...)
		return magiaPorId[id] or buscasOriginais[3](id, ...)
	end
end
-- avatares: no FolgaOt a recarga e de 15 minutos (no Tibia atual, 2 horas): ajusta a tabela do cliente
local AVATARES = {"Avatar of Steel", "Avatar of Light", "Avatar of Storm", "Avatar of Nature"}
local function ajustarAvatares()
	local tabela = SpellInfo and SpellInfo.Default
	if not tabela then
		return
	end
	for _, nome in ipairs(AVATARES) do
		if tabela[nome] then
			tabela[nome].exhaustion = 15 * 60 * 1000
		end
	end
end

local function tirarMagias()
	if buscasOriginais then
		Spells.getSpellDataByParamWords, Spells.getSpellDataByWords, Spells.getSpellDataById = unpack(buscasOriginais)
		buscasOriginais = nil
	end
end

-- Runas: o protocolo 8.60 nao manda o cooldown. Quando a runa e usada de verdade, o servidor manda
-- "Using one of 5 ultimate healing runes..." (ou "Using the last ... rune..."); com essa mensagem o cliente liga o
-- cooldown da runa e do grupo dela. Nao mexe nas funcoes de usar item (mouse e atalhos ficam como no cliente original).
local runaPorNome = nil
local function cooldownRunaDaMensagem(mode, text)
	if not text or not Spells or not SpellRunesData then
		return
	end
	local nome = text:match("^Using one of %d+ (.-)s%.%.%.") or text:match("^Using the last (.-)%.%.%.")
	if not nome then
		return
	end
	if not runaPorNome then
		runaPorNome = {}
		for _, r in pairs(SpellRunesData) do
			if r.name then
				runaPorNome[r.name:lower()] = r
			end
		end
	end
	local runa = runaPorNome[nome:lower()]
	if not runa then
		return
	end
	signalcall(g_game.onSpellCooldown, runa.id, runa.exhaustion or 2000)
	if runa.group then
		signalcall(g_game.onSpellGroupCooldown, runa.group, runa.exhaustion or 2000)
	end
end

-- Atalhos como no Tibia atual: quem manda nas teclas e a barra de acoes (F1-F12, Shift+F1-F12, Ctrl+F1-F12).
-- O gerenciador antigo de hotkeys (Ctrl+K) criava F1-F12 e Shift+F1-F4 vazios, que tiravam essas teclas da barra.
-- Aqui ele deixa de criar os vazios e os vazios ja salvos sao apagados (os que tem magia/texto/item continuam).
local function limparHotkeysVazias(no)
	if type(no) ~= 'table' then
		return false
	end
	local mudou = false
	for k, v in pairs(no) do
		if type(v) == 'table' then
			local ehHotkey = v.autoSend ~= nil or v.value ~= nil or v.itemId ~= nil or v.useType ~= nil or v.action ~= nil
			if ehHotkey or next(v) == nil then
				if (v.value == nil or tostring(v.value) == '') and v.itemId == nil and v.action == nil then
					no[k] = nil
					mudou = true
				end
			elseif limparHotkeysVazias(v) then
				mudou = true
			end
		end
	end
	return mudou
end
local function atalhosTibiaAtual()
	if modules.game_hotkeys and modules.game_hotkeys.setDefaultComboKeys then
		modules.game_hotkeys.setDefaultComboKeys({})
	end
	local no = g_settings.getNode('game_hotkeys')
	if no and limparHotkeysVazias(no) then
		g_settings.setNode('game_hotkeys', no)
		g_settings.save()
	end
end

-- Os arcos de vida (verde) e mana (azul) em volta do personagem (modulo game_healthcircle do OTClient)
-- pareciam uma "sombra" saindo do nada. Ficam desligados por padrao; quem quiser liga em Opcoes > Health Circle.
local function desligarCirculos()
	if g_settings.getBoolean('folgaot_circulos_padrao') then
		return
	end
	g_settings.set('folgaot_circulos_padrao', true)
	g_settings.set('healthcircle_hpcircle', true)
	g_settings.set('healthcircle_mpcircle', true)
	local hc = modules.game_healthcircle
	if hc then
		if hc.setHealthCircle then pcall(hc.setHealthCircle, false) end
		if hc.setManaCircle then pcall(hc.setManaCircle, false) end
	end
end

function init()
	g_window.setTitle('FolgaOt')
	atalhosTibiaAtual()
	trocarGetVocation()
	ProtocolGame.registerExtendedOpcode(OPCODE_VOCACAO, receberVocacao)
	ProtocolGame.registerExtendedOpcode(OPCODE_RECARGA, receberRecarga)
	connect(g_game, { onGameEnd = zerarVocacao })
	connect(g_game, { onTalk = cooldownDaFala })
	connect(g_game, { onTextMessage = cooldownRunaDaMensagem })
	adicionarMagias()
	ajustarAvatares()
	g_game.setCustomOs(temGraficos15() and CLIENTOS_FOLGAOT15 or CLIENTOS_FOLGAOT)
	connect(g_game, { onClientVersionChange = ligarMontarias })
	ligarMontarias(g_game.getClientVersion())
	limparInterface()
	desligarCirculos()
	scheduleEvent(function()
		desligarCirculos()
		aplicarGraficos()
		limparInterface()
		ajustarLogin()
	end, 500)
end

function terminate()
	disconnect(g_game, { onClientVersionChange = ligarMontarias })
	disconnect(g_game, { onGameEnd = zerarVocacao })
	disconnect(g_game, { onTalk = cooldownDaFala })
	disconnect(g_game, { onTextMessage = cooldownRunaDaMensagem })
	tirarMagias()
	pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_VOCACAO)
	pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_RECARGA)
	if getVocacaoOriginal then
		LocalPlayer.getVocation = getVocacaoOriginal
		getVocacaoOriginal = nil
	end
end
