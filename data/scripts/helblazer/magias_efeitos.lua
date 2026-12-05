--[[
	FolgaOt - efeitos das magias novas que precisam de evento (data/scripts/spells/tibia_atual.lua)
	- Avatar (uteta res ...), como no Canary: por 15 s recebe 15% menos dano e todo ataque e critico (+15% de dano)
	- Aura of Exposed Weakness: monstro marcado recebe 15% mais dano dos jogadores
	- Aura of Sapped Strength: monstro marcado causa 15% menos dano nos jogadores
	- Gift of Life (passiva, level 300+): uma vez a cada 30 min, um golpe mortal deixa 20% da vida
]]

local marcados = {}  -- [monsterId] = {exposto = fim, enfraquecido = fim}
local avatares = {}  -- [playerId] = fim
local STORAGE_GIFT = 47070
local GIFT_LEVEL, GIFT_ESPERA = 300, 30 * 60

function FolgaotMarcarMonstro(monster, tipo, segundos)
	local id = monster:getId()
	marcados[id] = marcados[id] or {}
	marcados[id][tipo] = os.time() + segundos
	monster:registerEvent("FolgaotAuraMonstro")
end

local function ativo(fim)
	return fim and fim >= os.time()
end

local EF_CRITICO = 173 -- efeito de golpe critico (pacote estendido)
local AVATAR_REDUCAO, AVATAR_CRITICO = 0.85, 1.15

-- o avatar marca os monstros por perto a cada segundo (o critico e aplicado no onHealthChange deles)
function FolgaotAvatar(player, segundos)
	local id = player:getId()
	avatares[id] = os.time() + segundos
	for i = 0, segundos do
		addEvent(function()
			local p = Player(id)
			if not p or not ativo(avatares[id]) then
				return
			end
			for _, c in ipairs(Game.getSpectators(p:getPosition(), false, false, 8, 8, 6, 6)) do
				if c:isMonster() then
					c:registerEvent("FolgaotAuraMonstro")
				end
			end
		end, i * 1000)
	end
end

-- atacante em avatar: dano +15% e efeito de critico no alvo
local function critico(alvo, attacker, primaryDamage, secondaryDamage)
	if attacker and attacker:isPlayer() and ativo(avatares[attacker:getId()]) then
		alvo:getPosition():sendMagicEffect(EF_CRITICO)
		return math.floor(primaryDamage * AVATAR_CRITICO), math.floor(secondaryDamage * AVATAR_CRITICO)
	end
	return primaryDamage, secondaryDamage
end

-- monstro marcado recebendo dano de jogador
local auraMonstro = CreatureEvent("FolgaotAuraMonstro")
function auraMonstro.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local m = marcados[creature:getId()]
	if m and ativo(m.exposto) and attacker and (attacker:isPlayer() or (attacker:getMaster() and attacker:getMaster():isPlayer())) then
		primaryDamage = math.floor(primaryDamage * 1.15)
		secondaryDamage = math.floor(secondaryDamage * 1.15)
	end
	primaryDamage, secondaryDamage = critico(creature, attacker, primaryDamage, secondaryDamage)
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
auraMonstro:register()

-- jogador recebendo dano
local jogador = CreatureEvent("FolgaotMagiasJogador")
function jogador.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	primaryDamage, secondaryDamage = critico(creature, attacker, primaryDamage, secondaryDamage)
	local fator = 1
	if ativo(avatares[creature:getId()]) then
		fator = fator * AVATAR_REDUCAO
	end
	if attacker and attacker:isMonster() then
		local m = marcados[attacker:getId()]
		if m and ativo(m.enfraquecido) then
			fator = fator * 0.85
		end
	end
	primaryDamage = math.floor(primaryDamage * fator)
	secondaryDamage = math.floor(secondaryDamage * fator)
	-- Gift of Life
	local total = math.abs(primaryDamage) + math.abs(secondaryDamage)
	if total >= creature:getHealth() and creature:getLevel() >= GIFT_LEVEL and creature:getStorageValue(STORAGE_GIFT) < os.time() then
		creature:setStorageValue(STORAGE_GIFT, os.time() + GIFT_ESPERA)
		local fica = math.floor(creature:getMaxHealth() * 0.2)
		creature:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
		creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Gift of Life! Voce escapou da morte (de novo em 30 minutos).")
		local dano = math.max(0, creature:getHealth() - fica)
		return -dano, primaryType, 0, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
jogador:register()

local login = CreatureEvent("FolgaotMagiasLogin")
function login.onLogin(player)
	player:registerEvent("FolgaotMagiasJogador")
	return true
end
login:register()

-- limpeza das marcas vencidas
local limpar = GlobalEvent("FolgaotMagiasLimpar")
function limpar.onThink(interval)
	local agora = os.time()
	for id, m in pairs(marcados) do
		if (m.exposto or 0) < agora and (m.enfraquecido or 0) < agora then
			marcados[id] = nil
		end
	end
	for id, fim in pairs(avatares) do
		if fim < agora then
			avatares[id] = nil
		end
	end
	return true
end
limpar:interval(60000)
limpar:register()
