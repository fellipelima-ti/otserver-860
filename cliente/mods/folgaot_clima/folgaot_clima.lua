-- FolgaOt - clima no mapa (efeito grafico do OTClient, so ao ar livre: andares 0 a 7)
--   neve: sempre nas terras geladas (Svargrond, ilhas de gelo, Folda, Vega e Senja);
--   chuva: quando o servidor manda (opcode 212, data/scripts/helblazer/clima.lua), em todo o mapa ao mesmo tempo;
--   calor: o ar treme nos desertos (Darashia, Ankrahmun);
--   neblina: nos pantanos de Venore.
-- Para desligar: Assistente -> Outros -> "Clima" (g_settings 'folgaot_clima').

local OPCODE = 212
local NEVE, CHUVA, CALOR, NEBLINA = 'FolgaOt - Neve', 'FolgaOt - Chuva', 'FolgaOt - Calor', 'FolgaOt - Neblina'
local REGIOES_NEVE = { -- x0, y0, x1, y1
	{31850, 30750, 32600, 31450}, -- Svargrond e as ilhas de gelo
	{31950, 31450, 32150, 31800}, -- Folda, Vega e Senja
}
local REGIOES_CALOR = {
	{33000, 32300, 33450, 32650}, -- deserto de Darashia
	{32950, 32650, 33320, 33000}, -- deserto de Ankrahmun
}
local REGIOES_NEBLINA = {
	{32760, 32130, 33080, 32360}, -- pantanos de Venore
}

local chovendo = false
local atual = nil
local ciclo = nil
local registrados = false

local function registrar()
	if registrados or not g_shaders then
		return
	end
	local ok = pcall(function()
		g_shaders.createFragmentShader(NEVE, '/mods/folgaot_clima/shaders/neve.frag', false)
		g_shaders.setupMapShader(NEVE)
		g_shaders.createFragmentShader(CHUVA, '/mods/folgaot_clima/shaders/chuva.frag', false)
		g_shaders.setupMapShader(CHUVA)
		g_shaders.createFragmentShader(CALOR, '/mods/folgaot_clima/shaders/calor.frag', false)
		g_shaders.setupMapShader(CALOR)
		g_shaders.createFragmentShader(NEBLINA, '/mods/folgaot_clima/shaders/neblina.frag', false)
		g_shaders.setupMapShader(NEBLINA)
	end)
	registrados = ok
end

local function naRegiao(lista, pos)
	for _, r in ipairs(lista) do
		if pos.x >= r[1] and pos.x <= r[3] and pos.y >= r[2] and pos.y <= r[4] then
			return true
		end
	end
	return false
end

local function naNeve(pos)
	for _, r in ipairs(REGIOES_NEVE) do
		if pos.x >= r[1] and pos.x <= r[3] and pos.y >= r[2] and pos.y <= r[4] then
			return true
		end
	end
	return false
end

function folgaotClimaLigado()
	return g_settings.getBoolean('folgaot_clima', true)
end

local function aplicar()
	local mapa = modules.game_interface and modules.game_interface.getMapPanel and modules.game_interface.getMapPanel()
	local player = g_game.getLocalPlayer()
	if not mapa or not player or not registrados then
		return
	end
	local pos = player:getPosition()
	local quer = nil
	if folgaotClimaLigado() and pos and pos.z <= 7 then
		if naNeve(pos) then
			quer = NEVE
		elseif chovendo then
			quer = CHUVA
		elseif naRegiao(REGIOES_CALOR, pos) then
			quer = CALOR
		elseif naRegiao(REGIOES_NEBLINA, pos) then
			quer = NEBLINA
		end
	end
	if quer ~= atual then
		atual = quer
		mapa:setShader(quer or 'Default')
	end
end

local function receber(protocol, opcode, buffer)
	chovendo = buffer == '1'
	aplicar()
end

local function aoEntrar()
	atual = false -- forca aplicar de novo
	aplicar()
end

local function aoSair()
	chovendo = false
	atual = nil
end

function init()
	registrar()
	ProtocolGame.registerExtendedOpcode(OPCODE, receber)
	connect(g_game, {onGameStart = aoEntrar, onGameEnd = aoSair})
	ciclo = cycleEvent(function()
		if g_game.isOnline() then
			aplicar()
		end
	end, 1000)
end

function terminate()
	pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE)
	disconnect(g_game, {onGameStart = aoEntrar, onGameEnd = aoSair})
	if ciclo then
		removeEvent(ciclo)
		ciclo = nil
	end
	local mapa = modules.game_interface and modules.game_interface.getMapPanel and modules.game_interface.getMapPanel()
	if mapa and atual then
		mapa:setShader('Default')
	end
end
