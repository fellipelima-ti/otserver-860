--[[
	FolgaOt - recompensa de boss como no Tibia atual (Reward Chest)

	Bosses de recompensa (rewardBoss = true nos monstros do Canary) nao soltam loot no corpo. Quando morrem, cada jogador
	que ajudou recebe o SEU loot, sorteado da lista do boss conforme a contribuicao (dano no boss + dano que levou dele):
	quem fez a sua parte recebe como se tivesse matado sozinho; quem fez mais tem mais chance, quem quase nao ajudou, menos.
	A recompensa chega numa bolsa: na mochila (ou no depot da cidade, se nao couber). Quem deslogou recebe ao entrar.
	Os bosses das salas do FolgaOt (data/scripts/helblazer/bosses.lua) continuam com o bau deles.
]]

local MIN_PARTE = 0.01          -- menos de 1% da contribuicao total: sem recompensa
local FATOR_MIN, FATOR_MAX = 0.25, 1.5
local BOLSA = 1987              -- bag

local stats = {} -- [bossId] = {[guid] = {dano, apanhou, nome}}

local function salasFolgaOt()
	local s = {}
	for _, b in ipairs(HELBLAZER_BOSSES or {}) do
		s[b.nome:lower()] = true
	end
	return s
end
local SALAS

function folgaotBossDeRecompensa(monster)
	if not monster or not monster:isMonster() then
		return false
	end
	SALAS = SALAS or salasFolgaOt()
	local nome = monster:getName():lower()
	return FOLGAOT_BOSS_RECOMPENSA and FOLGAOT_BOSS_RECOMPENSA[nome] and not SALAS[nome] or false
end

local function jogadorDe(criatura)
	if not criatura then
		return nil
	end
	if criatura:isPlayer() then
		return criatura
	end
	local m = criatura:getMaster()
	return m and m:isPlayer() and m or nil
end

local function somar(bossId, player, campo, valor)
	if valor <= 0 then
		return
	end
	stats[bossId] = stats[bossId] or {}
	local s = stats[bossId][player:getGuid()]
	if not s then
		s = {dano = 0, apanhou = 0, nome = player:getName()}
		stats[bossId][player:getGuid()] = s
	end
	s[campo] = s[campo] + valor
end

-- dano dos jogadores no boss
local dano = CreatureEvent("FolgaOtBossRecompensaDano")
function dano.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	local p = jogadorDe(attacker)
	if p and primaryType ~= COMBAT_HEALING then
		somar(creature:getId(), p, "dano", math.min(math.abs(primaryDamage) + math.abs(secondaryDamage), creature:getMaxHealth()))
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
dano:register()

-- dano que os jogadores levam do boss (quem segura o boss tambem conta)
local apanhou = CreatureEvent("FolgaOtBossRecompensaApanhou")
function apanhou.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if attacker and primaryType ~= COMBAT_HEALING then
		local boss = attacker:isMonster() and (attacker:getMaster() or attacker) or nil
		if boss and boss:isMonster() and folgaotBossDeRecompensa(boss) then
			somar(boss:getId(), creature, "apanhou", math.abs(primaryDamage) + math.abs(secondaryDamage))
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
apanhou:register()

-- sorteio do loot de um participante
local function sortear(lista, fator, saida)
	local taxa = configManager.getNumber(configKeys.RATE_LOOT)
	for _, l in ipairs(lista or {}) do
		local chance = math.floor(l.chance * fator * taxa)
		if math.random(1, 100000) <= chance then
			local qtd = math.random(1, math.max(1, l.maxCount))
			saida[#saida + 1] = {l.itemId, qtd, l.subType}
		end
		if l.childLoot and #l.childLoot > 0 then
			sortear(l.childLoot, fator, saida)
		end
	end
end

local function criarBolsa(bossNome, itens)
	local bolsa = Game.createItem(BOLSA, 1)
	if not bolsa then
		return nil
	end
	bolsa:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Recompensa de " .. bossNome .. ".")
	for _, it in ipairs(itens) do
		local tipo = ItemType(it[1])
		local qtd = it[2]
		while qtd > 0 do
			local n = tipo:isStackable() and math.min(qtd, 100) or 1
			local novo = Game.createItem(it[1], n)
			if novo then
				bolsa:addItemEx(novo)
			end
			qtd = qtd - n
		end
	end
	return bolsa
end

local function textoItens(itens)
	local t = {}
	for _, it in ipairs(itens) do
		t[#t + 1] = it[2] .. " " .. ItemType(it[1]):getName()
	end
	return #t > 0 and table.concat(t, ", ") or "nada desta vez"
end

local function entregar(player, bossNome, itens)
	local bolsa = criarBolsa(bossNome, itens)
	if not bolsa then
		return
	end
	local onde = "na sua mochila"
	if player:addItemEx(bolsa) ~= RETURNVALUE_NOERROR then
		local depot = player:getTown() and player:getDepotChest(player:getTown():getId(), true)
		if depot and depot:addItemEx(bolsa) == RETURNVALUE_NOERROR then
			onde = "no seu depot de " .. player:getTown():getName()
		else
			bolsa:remove()
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Boss] Sem espaco para a recompensa de " .. bossNome .. ". Avise um GM.")
			return
		end
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Boss] Sua recompensa de %s esta %s: %s.", bossNome, onde, textoItens(itens)))
end

-- quem deslogou recebe ao entrar
local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_recompensa_boss` (
		`id` int NOT NULL AUTO_INCREMENT, `player_id` int NOT NULL, `boss` varchar(100) NOT NULL, `itens` text NOT NULL,
		PRIMARY KEY (`id`), KEY (`player_id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
end

local function guardar(guid, bossNome, itens)
	local t = {}
	for _, it in ipairs(itens) do
		t[#t + 1] = it[1] .. ":" .. it[2]
	end
	db.query(string.format("INSERT INTO `folgaot_recompensa_boss` (`player_id`, `boss`, `itens`) VALUES (%d, %s, %s)",
		guid, db.escapeString(bossNome), db.escapeString(table.concat(t, ";"))))
end

local morte = CreatureEvent("FolgaOtBossRecompensaMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local id = creature:getId()
	local s = stats[id]
	stats[id] = nil
	if not s or not folgaotBossDeRecompensa(creature) then
		return true
	end
	local total = 0
	for _, v in pairs(s) do
		total = total + v.dano + v.apanhou
	end
	if total <= 0 then
		return true
	end
	local validos = {}
	for guid, v in pairs(s) do
		local parte = (v.dano + v.apanhou) / total
		if parte >= MIN_PARTE then
			validos[#validos + 1] = {guid = guid, parte = parte}
		end
	end
	local loot = creature:getType():getLoot()
	local nome = creature:getType():getNameDescription()
	for _, v in ipairs(validos) do
		local fator = math.max(FATOR_MIN, math.min(FATOR_MAX, v.parte * #validos))
		local itens = {}
		sortear(loot, fator, itens)
		local player = Player(v.guid)
		if player then
			entregar(player, nome, itens)
		elseif #itens > 0 then
			guardar(v.guid, nome, itens)
		end
	end
	return true
end
morte:register()

local login = CreatureEvent("FolgaOtBossRecompensaLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtBossRecompensaApanhou")
	local r = db.storeQuery("SELECT `id`, `boss`, `itens` FROM `folgaot_recompensa_boss` WHERE `player_id` = " .. player:getGuid())
	if r then
		local apagar = {}
		repeat
			local itens = {}
			for idItem, qtd in result.getString(r, "itens"):gmatch("(%d+):(%d+)") do
				itens[#itens + 1] = {tonumber(idItem), tonumber(qtd)}
			end
			entregar(player, result.getString(r, "boss"), itens)
			apagar[#apagar + 1] = result.getNumber(r, "id")
		until not result.next(r)
		result.free(r)
		db.query("DELETE FROM `folgaot_recompensa_boss` WHERE `id` IN (" .. table.concat(apagar, ",") .. ")")
	end
	return true
end
login:register()

local iniciar = GlobalEvent("FolgaOtBossRecompensaInstalar")
function iniciar.onStartup()
	instalar()
	local n = 0
	for _ in pairs(FOLGAOT_BOSS_RECOMPENSA or {}) do n = n + 1 end
	print(">> [Bosses] " .. n .. " bosses com recompensa por participante (como no Tibia atual)")
	return true
end
iniciar:register()
