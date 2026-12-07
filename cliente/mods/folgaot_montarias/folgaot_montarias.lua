-- FolgaOt - efeitos das montarias: algumas montarias andam com um efeito animado e uma luz em volta, conforme o tema
-- (fogo, gelo, sombra, luz, natureza, arcano, eletricidade), e quem tem VIP brilha com uma aura dourada.
-- Vale para todos os jogadores na tela.
-- Usa os "attached effects" do OTClient (o efeito segue a criatura). Desliga no Assistente -> Outros.

local BASE = 9100 -- ids dos nossos attached effects

-- tema -> efeito (numeracao do pacote estendido), luz (cor 8 bits do Tibia) e transparencia
local TEMAS = {
	fogo     = {efeito = 177, luz = 199, opacidade = 0.8},  -- faisca laranja
	gelo     = {efeito = 176, luz = 71,  opacidade = 0.8},  -- faisca azul
	sombra   = {efeito = 170, luz = 89,  opacidade = 0.55}, -- fumaca roxa
	luz      = {efeito = 181, luz = 210, opacidade = 0.8},  -- faisca amarela
	natureza = {efeito = 178, luz = 30,  opacidade = 0.8},  -- faisca verde
	arcano   = {efeito = 203, luz = 155, opacidade = 0.85}, -- brilho prismatico
	raio     = {efeito = 221, luz = 215, opacidade = 0.8},  -- faisca eletrica
}

-- looktype da montaria -> tema (nomes em data/XML/mounts.xml do servidor)
local MONTARIAS = {
	-- fogo
	[376] = 'fogo', [503] = 'fogo', [506] = 'fogo', [559] = 'fogo', [626] = 'fogo', [629] = 'fogo', [644] = 'fogo',
	[851] = 'fogo', [960] = 'fogo', [1017] = 'fogo', [1431] = 'fogo',
	-- gelo
	[390] = 'gelo', [502] = 'gelo', [631] = 'gelo', [648] = 'gelo', [674] = 'gelo', [850] = 'gelo', [903] = 'gelo',
	[1018] = 'gelo', [1151] = 'gelo', [1284] = 'gelo',
	-- sombra / fantasma
	[379] = 'sombra', [427] = 'sombra', [624] = 'sombra', [849] = 'sombra', [902] = 'sombra', [906] = 'sombra',
	[952] = 'sombra', [1027] = 'sombra', [1185] = 'sombra', [1269] = 'sombra', [1321] = 'sombra', [1389] = 'sombra',
	[1448] = 'sombra', [1493] = 'sombra',
	-- luz / dourado
	[571] = 'luz', [669] = 'luz', [950] = 'luz', [1164] = 'luz', [1286] = 'luz', [1336] = 'luz', [1455] = 'luz', [1491] = 'luz',
	-- natureza
	[627] = 'natureza', [628] = 'natureza', [647] = 'natureza', [650] = 'natureza', [870] = 'natureza', [951] = 'natureza',
	[959] = 'natureza', [1054] = 'natureza', [1453] = 'natureza', [1492] = 'natureza',
	-- arcano
	[848] = 'arcano', [890] = 'arcano', [1019] = 'arcano', [1101] = 'arcano', [1264] = 'arcano', [1265] = 'arcano',
	[1266] = 'arcano', [1390] = 'arcano', [1391] = 'arcano', [1454] = 'arcano',
	-- eletricidade
	[580] = 'raio', [630] = 'raio', [883] = 'raio', [889] = 'raio',
}

-- Brilho VIP: aura dourada em volta de quem tem VIP (o servidor manda os nomes pelo opcode 213: data/scripts/helblazer/brilho_vip.lua)
local OPCODE_VIP = 213
local ID_AURA = BASE + 50
local vips = {}

local idDoTema = {}
local comEfeito = {} -- creatureId -> id do attached effect posto
local comAura = {}   -- creatureId -> true
local ciclo = nil

local function registrar()
	local modulo = modules.game_attachedeffects
	local AEM = modulo and modulo.AttachedEffectManager
	if not AEM or not ThingCategoryEffect then
		return false
	end
	local i = 0
	for nome, t in pairs(TEMAS) do
		i = i + 1
		local id = BASE + i
		idDoTema[nome] = id
		pcall(AEM.register, id, 'FolgaOt montaria ' .. nome, t.efeito, ThingCategoryEffect, {
			speed = 0.6,
			opacity = t.opacidade,
			light = {color = t.luz, intensity = 2},
			drawOnUI = false,
			offset = {0, 6, false},
		})
	end
	pcall(AEM.register, ID_AURA, 'FolgaOt brilho VIP', 181, ThingCategoryEffect, {
		speed = 0.45,
		opacity = 0.85,
		light = {color = 210, intensity = 4},
		drawOnUI = false,
		offset = {0, 4, false},
	})
	return true
end

function folgaotBrilhoVipLigado()
	return g_settings.getBoolean('folgaot_brilho_vip', true)
end

local function receberVips(protocol, opcode, buffer)
	vips = {}
	for nome in tostring(buffer):gmatch("[^;]+") do
		vips[nome] = true
	end
end

function folgaotEfeitoMontariaLigado()
	return g_settings.getBoolean('folgaot_efeito_montaria', true)
end

local function tirar(criatura, id)
	pcall(function() criatura:detachEffectById(id) end)
end

local function sincronizar()
	local player = g_game.getLocalPlayer()
	if not player then
		return
	end
	local ligado = folgaotEfeitoMontariaLigado()
	local vistos = {}
	for _, c in ipairs(g_map.getSpectators(player:getPosition(), false)) do
		if c:isPlayer() then
			local cid = c:getId()
			vistos[cid] = true
			local outfit = c:getOutfit()
			local tema = ligado and outfit and outfit.mount and MONTARIAS[outfit.mount]
			local quer = tema and idDoTema[tema] or nil
			local tem = comEfeito[cid]
			if tem ~= quer then
				if tem then
					tirar(c, tem)
				end
				if quer then
					local efeito = g_attachedEffects.getById(quer)
					if efeito then
						c:attachEffect(efeito)
					end
				end
				comEfeito[cid] = quer
			end
			-- brilho VIP
			local querAura = folgaotBrilhoVipLigado() and vips[c:getName()] or false
			if querAura ~= (comAura[cid] or false) then
				if querAura then
					local aura = g_attachedEffects.getById(ID_AURA)
					if aura then
						c:attachEffect(aura)
					end
				else
					tirar(c, ID_AURA)
				end
				comAura[cid] = querAura or nil
			end
		end
	end
	for cid in pairs(comEfeito) do
		if not vistos[cid] then
			comEfeito[cid] = nil -- saiu da tela (o efeito vai junto com a criatura)
		end
	end
	for cid in pairs(comAura) do
		if not vistos[cid] then
			comAura[cid] = nil
		end
	end
end

local function aoSair()
	comEfeito = {}
	comAura = {}
	vips = {}
end

function init()
	if not registrar() then
		return
	end
	connect(g_game, {onGameEnd = aoSair})
	ProtocolGame.registerExtendedOpcode(OPCODE_VIP, receberVips)
	ciclo = cycleEvent(function()
		if g_game.isOnline() then
			sincronizar()
		end
	end, 400)
end

function terminate()
	disconnect(g_game, {onGameEnd = aoSair})
	pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_VIP)
	if ciclo then
		removeEvent(ciclo)
		ciclo = nil
	end
	local player = g_game.getLocalPlayer()
	if player then
		for _, c in ipairs(g_map.getSpectators(player:getPosition(), false)) do
			local id = comEfeito[c:getId()]
			if id then
				tirar(c, id)
			end
			if comAura[c:getId()] then
				tirar(c, ID_AURA)
			end
		end
	end
	comEfeito = {}
	comAura = {}
end
