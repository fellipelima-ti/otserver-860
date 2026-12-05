--[[
	FolgaOt - analisador de hunt (opcode 209)

	O OTClient ja tem os analisadores do Tibia atual (game_analyser: Hunting, Loot, Supply, Impact, Input, XP e Party
	Hunt), mas no 8.60 so o de XP recebe dados: os outros dependem de pacotes que o protocolo 8.60 nao tem.
	Este script manda esses dados por opcode e o mod do cliente (cliente/mods/folgaot_analisador) repassa para os
	analisadores do cliente:
	  dano causado e recebido (com elemento e quem bateu), cura, monstros mortos, loot (com o preco do Mercador de Loot,
	  data/lib/core/helblazer_precos_loot.lua), pocoes e runas gastas (com o preco de NPC) e o Party Hunt (loot, gastos,
	  dano e cura de cada membro do grupo, desde que o grupo foi formado ou desde o ultimo "reset").
	So manda para quem tem o mod (ele se anuncia com "ola"). Junta tudo e manda 1 vez por segundo.
]]

local OPCODE = 209

-- elemento do TFS -> numero do cliente (0 fisico, 1 fogo, 2 terra, 3 energia, 4 gelo, 5 sagrado, 6 morte,
-- 7 cura, 8 afogamento, 9 roubo de vida, 10 roubo de mana)
local ELEMENTO = {
	[COMBAT_PHYSICALDAMAGE] = 0, [COMBAT_FIREDAMAGE] = 1, [COMBAT_EARTHDAMAGE] = 2, [COMBAT_ENERGYDAMAGE] = 3,
	[COMBAT_ICEDAMAGE] = 4, [COMBAT_HOLYDAMAGE] = 5, [COMBAT_DEATHDAMAGE] = 6, [COMBAT_HEALING] = 7,
	[COMBAT_DROWNDAMAGE] = 8, [COMBAT_LIFEDRAIN] = 9, [COMBAT_MANADRAIN] = 10,
}

-- preco de NPC dos gastos (pocao: por unidade; runa: por carga)
local GASTOS = {
	["health potion"] = 45, ["mana potion"] = 50, ["strong health potion"] = 100, ["strong mana potion"] = 80,
	["great health potion"] = 190, ["great mana potion"] = 120, ["great spirit potion"] = 190,
	["ultimate health potion"] = 310, ["ultimate mana potion"] = 350, ["ultimate spirit potion"] = 440,
	["supreme health potion"] = 625, ["small health potion"] = 20,
	["sudden death rune"] = 108, ["ultimate healing rune"] = 175, ["intense healing rune"] = 95,
	["great fireball rune"] = 45, ["avalanche rune"] = 45, ["thunderstorm rune"] = 45, ["stone shower rune"] = 45,
	["explosion rune"] = 32, ["heavy magic missile rune"] = 12, ["icicle rune"] = 30, ["fireball rune"] = 30,
	["stalagmite rune"] = 30, ["magic wall rune"] = 116, ["paralyze rune"] = 700, ["energy bomb rune"] = 203,
	["fire bomb rune"] = 47, ["poison bomb rune"] = 85, ["soulfire rune"] = 46, ["holy missile rune"] = 16,
	["energy wall rune"] = 85, ["fire wall rune"] = 61, ["energy field rune"] = 38, ["light magic missile rune"] = 4,
	["destroy field rune"] = 15, ["wild growth rune"] = 160, ["convince creature rune"] = 80,
	["power bolt"] = 7, ["onyx arrow"] = 7, ["infernal bolt"] = 12, ["sniper arrow"] = 5, ["piercing bolt"] = 5,
	["burst arrow"] = 3, ["royal spear"] = 15, ["enchanted spear"] = 30, ["assassin star"] = 100,
}
local gastoId = {} -- id do servidor -> {preco, cliente, runa}

local comMod = {}   -- [pid] = true
local fila = {}     -- [pid] = {i = {chave -> {tipo, valor, elemento, alvo}}, k = {}, l = {}, s = {}}
local contagem = {} -- [pid] = {[id] = quantidade} (para achar o que foi gasto)
local grupos = {}   -- [id do lider] = {inicio, membros = {[guid] = {loot, gasto, dano, cura}}}

local function filaDe(pid)
	local f = fila[pid]
	if not f then
		f = {i = {}, k = {}, l = {}, s = {}}
		fila[pid] = f
	end
	return f
end

local function grupoDe(player)
	local party = player:getParty()
	if not party then
		return nil
	end
	local lider = party:getLeader()
	if not lider then
		return nil
	end
	local g = grupos[lider:getId()]
	if not g then
		g = {inicio = os.time(), membros = {}}
		grupos[lider:getId()] = g
	end
	local m = g.membros[player:getGuid()]
	if not m then
		m = {0, 0, 0, 0}
		g.membros[player:getGuid()] = m
	end
	return m
end

local function somarGrupo(player, campo, valor)
	local m = grupoDe(player)
	if m then
		m[campo] = m[campo] + valor
	end
end

local function impacto(player, tipo, valor, elemento, alvo)
	if valor <= 0 then
		return
	end
	if tipo == 1 then
		somarGrupo(player, 3, valor)
	elseif tipo == 0 then
		somarGrupo(player, 4, valor)
	end
	if not comMod[player:getId()] then
		return
	end
	local f = filaDe(player:getId())
	local chave = tipo .. ":" .. elemento .. ":" .. (alvo or "")
	local x = f.i[chave]
	if x then
		x[2] = x[2] + valor
	else
		f.i[chave] = {tipo, valor, elemento, alvo or ""}
	end
end

local function dono(c)
	if not c then
		return nil
	end
	if c:isPlayer() then
		return c
	end
	local m = c:getMaster()
	return m and m:isPlayer() and m or nil
end

-- dano causado nos monstros
local danoMonstro = CreatureEvent("FolgaOtAnalisadorMonstro")
function danoMonstro.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	local p = dono(attacker)
	if p and primaryType ~= COMBAT_HEALING then
		local a, b = math.abs(primaryDamage), math.abs(secondaryDamage)
		local vida = creature:getHealth()
		impacto(p, 1, math.min(a, vida), ELEMENTO[primaryType] or 0)
		if b > 0 then
			impacto(p, 1, math.min(b, math.max(0, vida - a)), ELEMENTO[secondaryType] or 0)
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
danoMonstro:register()

-- dano recebido e cura
local danoJogador = CreatureEvent("FolgaOtAnalisadorJogador")
function danoJogador.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	local a, b = math.abs(primaryDamage), math.abs(secondaryDamage)
	if primaryType == COMBAT_HEALING then
		local curador = dono(attacker) or creature
		impacto(curador, 0, math.min(a, creature:getMaxHealth() - creature:getHealth()), 7)
	elseif attacker and attacker:isMonster() then
		local nome = attacker:getName()
		impacto(creature, 2, a, ELEMENTO[primaryType] or 0, nome)
		if b > 0 then
			impacto(creature, 2, b, ELEMENTO[secondaryType] or 0, nome)
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
danoJogador:register()

-- monstros mortos e loot (depois do loot normal e da raridade, antes da coleta automatica: indice 9)
local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	local player = Player(corpse:getCorpseOwner())
	if not player then
		return
	end
	local itens, total = {}, 0
	if corpse:isContainer() then
		for _, it in ipairs(corpse:getItems(true)) do
			if not it:isContainer() or it:getSize() == 0 then
				local preco = (HELBLAZER_PRECOS_LOOT or {})[it:getId()] or 0
				if it:getId() == 2148 then preco = 1 elseif it:getId() == 2152 then preco = 100 elseif it:getId() == 2160 then preco = 10000 end
				total = total + preco * it:getCount()
				itens[#itens + 1] = {ItemType(it:getId()):getClientId(), it:getCount(), it:getName(), preco}
			end
		end
	end
	somarGrupo(player, 1, total)
	if comMod[player:getId()] then
		local f = filaDe(player:getId())
		local o = monster:getOutfit()
		f.k[#f.k + 1] = {monster:getName(), o.lookType or 0, o.lookHead or 0, o.lookBody or 0, o.lookLegs or 0, o.lookFeet or 0, itens}
		for _, x in ipairs(itens) do
			f.l[#f.l + 1] = x
		end
	end
end
loot:register(9)

-- gastos: compara pocoes, runas e municao a cada segundo (fora de area protegida)
local function contar(player)
	local c = {}
	local function somar(it)
		local g = gastoId[it:getId()]
		if g then
			local n = g.runa and math.max(1, it:getCharges()) or it:getCount()
			c[it:getId()] = (c[it:getId()] or 0) + n
		end
		if it:isContainer() then
			for _, dentro in ipairs(it:getItems()) do
				somar(dentro)
			end
		end
	end
	for slot = 1, 10 do
		local it = player:getSlotItem(slot)
		if it then somar(it) end
	end
	return c
end

local function gastos(player)
	local pid = player:getId()
	local agora = contar(player)
	local antes = contagem[pid]
	contagem[pid] = agora
	if not antes then
		return
	end
	local tile = Tile(player:getPosition())
	if tile and tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return
	end
	for id, n in pairs(antes) do
		local menos = n - (agora[id] or 0)
		if menos > 0 and menos <= 30 then
			local g = gastoId[id]
			somarGrupo(player, 2, g.preco * menos)
			local f = filaDe(pid)
			for _ = 1, menos do
				f.s[#f.s + 1] = {g.cliente, g.preco}
			end
		end
	end
end

local function dadosGrupo(player)
	local party = player:getParty()
	local lider = party and party:getLeader()
	local g = lider and grupos[lider:getId()]
	if not g then
		return nil
	end
	local membros = party:getMembers()
	table.insert(membros, 1, lider)
	local dados, nomes = {}, {}
	for _, m in ipairs(membros) do
		local s = g.membros[m:getGuid()] or {0, 0, 0, 0}
		dados[#dados + 1] = {m:getId(), 0, s[1], s[2], s[3], s[4]}
		nomes[#nomes + 1] = {m:getId(), m:getName()}
	end
	return {os.time() - g.inicio, lider:getId(), dados, nomes}
end

local tique = 0
local enviar = GlobalEvent("FolgaOtAnalisador")
function enviar.onThink(interval)
	tique = tique + 1
	for pid in pairs(comMod) do
		local p = Player(pid)
		if not p then
			comMod[pid], fila[pid], contagem[pid] = nil, nil, nil
		else
			gastos(p)
			local f = fila[pid]
			local msg = {}
			if f then
				local i = {}
				for _, x in pairs(f.i) do i[#i + 1] = x end
				if #i > 0 then msg.i = i end
				if #f.k > 0 then msg.k = f.k end
				if #f.l > 0 then msg.l = f.l end
				if #f.s > 0 then msg.s = f.s end
				fila[pid] = nil
			end
			if tique % 2 == 0 then
				msg.p = dadosGrupo(p) or false
			end
			if next(msg) then
				p:sendExtendedOpcode(OPCODE, json.encode(msg))
			end
		end
	end
	-- grupos que acabaram
	if tique % 30 == 0 then
		for lid in pairs(grupos) do
			local l = Player(lid)
			if not l or not l:getParty() or l:getParty():getLeader():getId() ~= lid then
				grupos[lid] = nil
			end
		end
	end
	return true
end
enviar:interval(1000)
enviar:register()

local opcode = CreatureEvent("FolgaOtAnalisadorOpcode")
function opcode.onExtendedOpcode(player, op, buffer)
	if op ~= OPCODE then
		return true
	end
	if buffer == "ola" then
		comMod[player:getId()] = true
		contagem[player:getId()] = nil
	elseif buffer == "reset" then
		-- so o lider zera o Party Hunt
		local party = player:getParty()
		if party and party:getLeader():getId() == player:getId() then
			grupos[player:getId()] = {inicio = os.time(), membros = {}}
		end
	end
	return true
end
opcode:register()

local login = CreatureEvent("FolgaOtAnalisadorLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtAnalisadorOpcode")
	player:registerEvent("FolgaOtAnalisadorJogador")
	return true
end
login:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtAnalisadorMonstro")
	return true
end
nascer:register()

local iniciar = GlobalEvent("FolgaOtAnalisadorIniciar")
function iniciar.onStartup()
	local n = 0
	for nome, preco in pairs(GASTOS) do
		local t = ItemType(nome)
		if t and t:getId() ~= 0 then
			gastoId[t:getId()] = {preco = preco, cliente = t:getClientId(), runa = t:isRune()}
			n = n + 1
		end
	end
	print(">> [Analisador] " .. n .. " itens de gasto conhecidos")
	return true
end
iniciar:register()
