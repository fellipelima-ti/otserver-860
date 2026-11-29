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

function init()
	g_window.setTitle('FolgaOt')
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
end
