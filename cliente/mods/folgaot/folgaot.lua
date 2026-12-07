-- FolgaOt: visual do cliente
-- 1) Na primeira vez, liga as opcoes graficas bonitas (o jogador pode mudar depois em Options).
-- 2) Esconde o que nao usamos: painel de baixo (boosted/eventos de servidor web) e links de Discord/YouTube.
--    Login no centro da tela.
-- 3) Nome FolgaOt no titulo da janela.
-- 4) Montarias (precisa do pacote de sprites estendido em data/things/860).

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

local function ligarMontarias(versao)
	if versao and versao > 0 and versao < 870 then
		g_game.enableFeature(GamePlayerMounts)
	end
end

-- Vocacao: o protocolo 8.60 nao manda a vocacao; o servidor manda pelo opcode 210 (data/scripts/helblazer/vocacao_cliente.lua).
-- Sem isso a barra de atalhos achava que o jogador nao tinha vocacao e mostrava todas as magias apagadas.
local OPCODE_VOCACAO = 210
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
		signalcall(g_game.onSpellCooldown, spell.id, spell.exhaustion)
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
	{230, "Golpe da Lua Vermelha", "exori lua", 6000, 1, {4, 8}},
	{231, "Grito do Guerreiro", "utito folga", 30000, 3, {4, 8}},
	{232, "Chuva de Flechas", "exevo flecha", 8000, 1, {3, 7}},
	{233, "Luz Divina", "exura folga", 10000, 2, {3, 7}},
	{234, "Tempestade Eletrica", "exevo folga vis", 12000, 1, {1, 5}},
	{235, "Explosao Rubra", "exori folga flam", 4000, 1, {1, 5}},
	{236, "Raizes da Terra", "exevo folga tera", 12000, 1, {2, 6}},
	{237, "Bencao da Floresta", "exura gran folga", 10000, 2, {2, 6}},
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
local function tirarMagias()
	if buscasOriginais then
		Spells.getSpellDataByParamWords, Spells.getSpellDataByWords, Spells.getSpellDataById = unpack(buscasOriginais)
		buscasOriginais = nil
	end
end

-- Runas: o servidor nao avisa quando a runa e usada; o cliente liga o cooldown ao usar a runa, a nao ser que o
-- servidor responda logo em seguida que nao deu (exhausted, sem alvo, etc.).
local ultimoErro = 0
local function guardarErro(mode, text)
	if mode == MessageModes.Failure or mode == MessageModes.Warning then
		ultimoErro = g_clock.millis()
	end
end

local function cooldownRuna(itemId)
	local runa = Spells and Spells.getRuneSpellByItem and Spells.getRuneSpellByItem(itemId)
	if not runa then
		return
	end
	local usou = g_clock.millis()
	scheduleEvent(function()
		if ultimoErro >= usou or not g_game.isOnline() then
			return
		end
		signalcall(g_game.onSpellCooldown, runa.id, runa.exhaustion or 2000)
		if runa.group then
			signalcall(g_game.onSpellGroupCooldown, runa.group, runa.exhaustion or 2000)
		end
	end, 300)
end

local useWithOriginal, useInvWithOriginal
local function ligarRunas()
	if useWithOriginal then
		return
	end
	useWithOriginal = g_game.useWith
	useInvWithOriginal = g_game.useInventoryItemWith
	g_game.useWith = function(item, alvo, ...)
		local ok, id = pcall(function() return item:getId() end)
		if ok and id then
			cooldownRuna(id)
		end
		return useWithOriginal(item, alvo, ...)
	end
	g_game.useInventoryItemWith = function(itemId, alvo, ...)
		cooldownRuna(itemId)
		return useInvWithOriginal(itemId, alvo, ...)
	end
end

local function desligarRunas()
	if useWithOriginal then
		g_game.useWith = useWithOriginal
		g_game.useInventoryItemWith = useInvWithOriginal
		useWithOriginal, useInvWithOriginal = nil, nil
	end
end

function init()
	g_window.setTitle('FolgaOt')
	trocarGetVocation()
	ProtocolGame.registerExtendedOpcode(OPCODE_VOCACAO, receberVocacao)
	connect(g_game, { onGameEnd = zerarVocacao })
	connect(g_game, { onTalk = cooldownDaFala })
	connect(g_game, { onTextMessage = guardarErro })
	adicionarMagias()
	ligarRunas()
	g_game.setCustomOs(CLIENTOS_FOLGAOT)
	connect(g_game, { onClientVersionChange = ligarMontarias })
	ligarMontarias(g_game.getClientVersion())
	limparInterface()
	scheduleEvent(function()
		aplicarGraficos()
		limparInterface()
		ajustarLogin()
	end, 500)
end

function terminate()
	disconnect(g_game, { onClientVersionChange = ligarMontarias })
	disconnect(g_game, { onGameEnd = zerarVocacao })
	disconnect(g_game, { onTalk = cooldownDaFala })
	disconnect(g_game, { onTextMessage = guardarErro })
	desligarRunas()
	tirarMagias()
	pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_VOCACAO)
	if getVocacaoOriginal then
		LocalPlayer.getVocation = getVocacaoOriginal
		getVocacaoOriginal = nil
	end
end
