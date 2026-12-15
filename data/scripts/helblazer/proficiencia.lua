--[[
	FolgaOt - Proficiencia de arma (como a Weapon Proficiency do Tibia atual, simplificada)
	  - cada arma (o tipo do item: magic sword, bow, wand of inferno...) tem a sua proficiencia;
	  - matar monstros com a arma na mao da a ela a experiencia do monstro (sem rates);
	  - 7 niveis; em cada nivel o jogador escolhe 1 de 2 vantagens (dano, critico, roubo de vida/mana, dano em boss);
	  - as vantagens valem enquanto a arma estiver na mao, para todo dano contra monstros (ataques e magias).
	Comandos:
	  !proficiencia                     arma na mao: nivel, experiencia, vantagens e escolhas pendentes
	  !proficiencia escolher <nivel> <1/2>
	  !proficiencia trocar               zera as escolhas da arma na mao (custa PROFICIENCIA.custoTroca x nivel em gold)
	  !proficiencia lista                as suas armas com proficiencia
	Dados: tabela folgaot_proficiencia (criada sozinha).
]]

PROFICIENCIA = {
	niveis = {10000, 50000, 200000, 600000, 1500000, 4000000, 10000000}, -- experiencia total para cada nivel
	critico = 0.5,         -- dano extra base do critico (+50%)
	custoTroca = 100000,   -- gold por nivel para refazer as escolhas
	vantagens = {
		{{dano = 3}, {crit = 2}},
		{{vida = 1}, {mana = 1}},
		{{boss = 5}, {critDano = 10}},
		{{dano = 4}, {crit = 3}},
		{{vida = 2}, {mana = 2}},
		{{boss = 8}, {critDano = 15}},
		{{dano = 5}, {crit = 5}},
	},
}
local P = PROFICIENCIA

local NOMES = {
	dano = "+%d%% de dano", crit = "+%d%% de chance de critico", vida = "%d%% do dano vira vida",
	mana = "%d%% do dano vira mana", boss = "+%d%% de dano em bosses", critDano = "+%d%% de dano no critico",
}

local function textoVantagem(v)
	for k, n in pairs(v) do
		return string.format(NOMES[k], n)
	end
	return ""
end

-- ------------------------------------------------------------------ dados
local cache = {} -- guid -> itemid -> {exp, escolhas = "1201..."}

db.query([[CREATE TABLE IF NOT EXISTS `folgaot_proficiencia` (
	`player_id` int NOT NULL, `itemid` int NOT NULL,
	`exp` bigint unsigned NOT NULL DEFAULT 0, `escolhas` varchar(16) NOT NULL DEFAULT '',
	PRIMARY KEY (`player_id`, `itemid`),
	FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])

local function carregar(guid)
	if cache[guid] then
		return cache[guid]
	end
	local t = {}
	local r = db.storeQuery("SELECT `itemid`, `exp`, `escolhas` FROM `folgaot_proficiencia` WHERE `player_id` = " .. guid)
	if r then
		repeat
			t[result.getNumber(r, "itemid")] = {exp = result.getNumber(r, "exp"), escolhas = result.getString(r, "escolhas")}
		until not result.next(r)
		result.free(r)
	end
	cache[guid] = t
	return t
end

local function salvar(guid, itemid)
	local p = cache[guid] and cache[guid][itemid]
	if p then
		db.asyncQuery(string.format("INSERT INTO `folgaot_proficiencia` (`player_id`, `itemid`, `exp`, `escolhas`) VALUES (%d, %d, %d, %s) ON DUPLICATE KEY UPDATE `exp` = VALUES(`exp`), `escolhas` = VALUES(`escolhas`)",
			guid, itemid, p.exp, db.escapeString(p.escolhas)))
	end
end

local function nivelDe(exp)
	local n = 0
	for i, e in ipairs(P.niveis) do
		if exp >= e then
			n = i
		end
	end
	return n
end

-- arma na mao (nao escudo, nao municao)
local function armaNaMao(player)
	for _, slot in ipairs({CONST_SLOT_LEFT, CONST_SLOT_RIGHT}) do
		local item = player:getSlotItem(slot)
		if item then
			local wt = item:getType():getWeaponType()
			if wt ~= WEAPON_NONE and wt ~= WEAPON_SHIELD and wt ~= WEAPON_AMMO then
				return item
			end
		end
	end
end

-- soma das vantagens escolhidas da arma na mao (cache por jogador ate trocar de arma ou escolher)
local bonusCache = {}
local function bonus(player)
	local arma = armaNaMao(player)
	if not arma then
		return nil
	end
	local id = arma:getId()
	local c = bonusCache[player:getId()]
	if c and c.id == id then
		return c.b
	end
	local p = carregar(player:getGuid())[id]
	local b = nil
	if p and p.escolhas ~= "" then
		b = {dano = 0, crit = 0, vida = 0, mana = 0, boss = 0, critDano = 0}
		local nivel = nivelDe(p.exp)
		for i = 1, math.min(#p.escolhas, nivel) do
			local o = tonumber(p.escolhas:sub(i, i)) or 0
			local v = P.vantagens[i][o]
			if v then
				for k, n in pairs(v) do
					b[k] = b[k] + n
				end
			end
		end
	end
	bonusCache[player:getId()] = {id = id, b = b}
	return b
end

local function limparBonus(player)
	bonusCache[player:getId()] = nil
end

-- ------------------------------------------------------------------ experiencia por morte
local mortes = CreatureEvent("FolgaOtProficienciaKill")
function mortes.onKill(player, target)
	if not target:isMonster() or target:getMaster() then
		return true
	end
	local arma = armaNaMao(player)
	if not arma then
		return true
	end
	local exp = target:getType():experience()
	if exp <= 0 then
		return true
	end
	local guid, id = player:getGuid(), arma:getId()
	local dados = carregar(guid)
	local p = dados[id]
	if not p then
		p = {exp = 0, escolhas = ""}
		dados[id] = p
	end
	local antes = nivelDe(p.exp)
	p.exp = p.exp + exp
	local depois = nivelDe(p.exp)
	if depois > antes then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
			"[Proficiencia] %s chegou ao nivel %d! Escolha a vantagem: !proficiencia", arma:getType():getName(), depois))
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
		salvar(guid, id)
	elseif math.random(10) == 1 then
		salvar(guid, id)
	end
	return true
end
mortes:register()

-- ------------------------------------------------------------------ efeito no dano
local dano = CreatureEvent("FolgaOtProficienciaMonstro")
function dano.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if attacker and attacker:isPlayer() and primaryType ~= COMBAT_HEALING and primaryDamage + secondaryDamage > 0 then
		local b = bonus(attacker)
		if b then
			local mult = 1 + b.dano / 100
			if b.boss > 0 and creature:isMonster() and creature:getType():isBoss() then
				mult = mult + b.boss / 100
			end
			if b.crit > 0 and math.random(100) <= b.crit then
				mult = mult * (1 + P.critico + b.critDano / 100)
				creature:getPosition():sendMagicEffect(CONST_ME_CRITICAL_DAMAGE)
			end
			primaryDamage = math.floor(primaryDamage * mult)
			secondaryDamage = math.floor(secondaryDamage * mult)
			local total = primaryDamage + secondaryDamage
			if b.vida > 0 then
				attacker:addHealth(math.floor(total * b.vida / 100))
			end
			if b.mana > 0 then
				attacker:addMana(math.floor(total * b.mana / 100))
			end
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
dano:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtProficienciaMonstro")
	return true
end
nascer:register()

-- ------------------------------------------------------------------ login / logout
local login = CreatureEvent("FolgaOtProficienciaLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtProficienciaKill")
	player:registerEvent("FolgaOtProficienciaOpcode")
	player:registerEvent("FolgaOtProficienciaLogout")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtProficienciaLogout")
function logout.onLogout(player)
	local guid = player:getGuid()
	for id in pairs(cache[guid] or {}) do
		salvar(guid, id)
	end
	cache[guid] = nil
	bonusCache[player:getId()] = nil
	return true
end
logout:register()

-- ------------------------------------------------------------------ comando
local function mostrar(player)
	local arma = armaNaMao(player)
	if not arma then
		player:sendCancelMessage("Segure uma arma (espada, machado, clava, arco, varinha...) para ver a proficiencia dela.")
		return
	end
	local id = arma:getId()
	local p = carregar(player:getGuid())[id] or {exp = 0, escolhas = ""}
	local nivel = nivelDe(p.exp)
	local linhas = {string.format("Proficiencia: %s - nivel %d de %d", arma:getType():getName(), nivel, #P.niveis)}
	if nivel < #P.niveis then
		linhas[#linhas + 1] = string.format("Experiencia: %d / %d (mate monstros com esta arma na mao)", p.exp, P.niveis[nivel + 1])
	else
		linhas[#linhas + 1] = string.format("Experiencia: %d (nivel maximo)", p.exp)
	end
	linhas[#linhas + 1] = ""
	for i, ops in ipairs(P.vantagens) do
		local escolha = tonumber(p.escolhas:sub(i, i))
		local partes = {}
		for o, v in ipairs(ops) do
			partes[#partes + 1] = string.format("%s%d) %s", escolha == o and "[X] " or "", o, textoVantagem(v))
		end
		local estado
		if i > nivel then
			estado = string.format("(libera com %d de experiencia)", P.niveis[i])
		elseif not escolha then
			estado = string.format("ESCOLHA: !proficiencia escolher %d 1 (ou 2)", i)
		else
			estado = ""
		end
		linhas[#linhas + 1] = string.format("Nivel %d: %s %s", i, table.concat(partes, "  |  "), estado)
	end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = string.format("Critico: +%d%% de dano base. Refazer as escolhas: !proficiencia trocar (%d gold por nivel).",
		P.critico * 100, P.custoTroca)
	player:showTextDialog(arma:getId(), table.concat(linhas, "\n"))
end

-- acoes (comando e janela do cliente): devolvem ok, mensagem
local function escolher(player, nivel, opcao)
	local arma = armaNaMao(player)
	if not arma then
		return false, "Segure a arma na mao."
	end
	local guid, id = player:getGuid(), arma:getId()
	local dados = carregar(guid)
	local p = dados[id] or {exp = 0, escolhas = ""}
	dados[id] = p
	if not nivel or not opcao or not P.vantagens[nivel] or not P.vantagens[nivel][opcao] then
		return false, "Use: !proficiencia escolher <nivel> <1 ou 2>"
	end
	if nivel > nivelDe(p.exp) then
		return false, "A arma ainda nao chegou a esse nivel."
	end
	if nivel ~= #p.escolhas + 1 then
		return false, tonumber(p.escolhas:sub(nivel, nivel)) and "Esse nivel ja foi escolhido (trocar refaz tudo)."
			or string.format("Escolha os niveis em ordem: o proximo e o %d.", #p.escolhas + 1)
	end
	p.escolhas = p.escolhas .. opcao
	salvar(guid, id)
	limparBonus(player)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	return true, string.format("[Proficiencia] %s, nivel %d: %s.", arma:getType():getName(), nivel, textoVantagem(P.vantagens[nivel][opcao]))
end

local function trocar(player)
	local arma = armaNaMao(player)
	local p = arma and carregar(player:getGuid())[arma:getId()]
	if not p or p.escolhas == "" then
		return false, "Essa arma nao tem escolhas para refazer."
	end
	local custo = #p.escolhas * P.custoTroca
	if not player:removeTotalMoney(custo) then
		return false, string.format("Refazer custa %d gold (mochila ou banco).", custo)
	end
	p.escolhas = ""
	salvar(player:getGuid(), arma:getId())
	limparBonus(player)
	return true, string.format("[Proficiencia] Escolhas da %s zeradas (%d gold). Escolha de novo.", arma:getType():getName(), custo)
end

local function listaArmas(player)
	local l = {}
	for id, p in pairs(carregar(player:getGuid())) do
		local it = ItemType(id)
		l[#l + 1] = {nome = it:getName(), item = it:getClientId(), nivel = nivelDe(p.exp), exp = p.exp}
	end
	table.sort(l, function(a, b) return a.exp > b.exp end)
	return l
end

-- ------------------------------------------------------------------ janela do OTClient FolgaOt (cliente/mods/folgaot_proficiencia)
local OPCODE = 216
local function enviar(player, acao, dados)
	player:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = dados or {}}))
end

local function estadoJanela(player)
	local d = {max = #P.niveis, custoTroca = P.custoTroca, critico = math.floor(P.critico * 100), niveis = {}}
	local arma = armaNaMao(player)
	if arma then
		local p = carregar(player:getGuid())[arma:getId()] or {exp = 0, escolhas = ""}
		local nivel = nivelDe(p.exp)
		d.arma = {nome = arma:getType():getName(), item = arma:getType():getClientId()}
		d.nivel, d.exp = nivel, p.exp
		d.anterior = nivel > 0 and P.niveis[nivel] or 0
		d.proximo = P.niveis[nivel + 1]
		for i, ops in ipairs(P.vantagens) do
			local n = {meta = P.niveis[i], liberado = i <= nivel, escolha = tonumber(p.escolhas:sub(i, i)) or 0, opcoes = {}}
			n.podeEscolher = n.liberado and n.escolha == 0 and i == #p.escolhas + 1
			for _, v in ipairs(ops) do
				n.opcoes[#n.opcoes + 1] = textoVantagem(v)
			end
			d.niveis[#d.niveis + 1] = n
		end
	end
	local armas = listaArmas(player)
	d.armas = {}
	for i = 1, math.min(12, #armas) do
		d.armas[i] = armas[i]
	end
	return d
end

local ext = CreatureEvent("FolgaOtProficienciaOpcode")
function ext.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE then
		return
	end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then
		return
	end
	local d = type(p.data) == "table" and p.data or {}
	if p.action == "escolher" then
		local certo, msg = escolher(player, tonumber(d.nivel), tonumber(d.opcao))
		enviar(player, "msg", {texto = msg, erro = not certo})
		if certo then player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg) end
	elseif p.action == "trocar" then
		local certo, msg = trocar(player)
		enviar(player, "msg", {texto = msg, erro = not certo})
	end
	enviar(player, "estado", estadoJanela(player))
end
ext:register()

local cmd = TalkAction("!proficiencia")
function cmd.onSay(player, words, param)
	local partes = {}
	for w in (param or ""):gmatch("%S+") do
		partes[#partes + 1] = w:lower()
	end
	local acao = partes[1]
	if acao == "escolher" then
		local certo, msg = escolher(player, tonumber(partes[2]), tonumber(partes[3]))
		if certo then player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg) else player:sendCancelMessage(msg) end
		return false
	elseif acao == "trocar" then
		local certo, msg = trocar(player)
		if certo then player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg) else player:sendCancelMessage(msg) end
		return false
	elseif acao == "lista" then
		local linhas = {"Suas armas com proficiencia:", ""}
		for i, a in ipairs(listaArmas(player)) do
			if i > 40 then break end
			linhas[#linhas + 1] = string.format("%s - nivel %d (%d de experiencia)", a.nome, a.nivel, a.exp)
		end
		if #linhas == 2 then
			linhas[#linhas + 1] = "nenhuma ainda. Mate monstros com uma arma na mao."
		end
		player:showTextDialog(1950, table.concat(linhas, "\n"))
		return false
	end
	if player:isUsingOtClient() then
		enviar(player, "abrir")
		enviar(player, "estado", estadoJanela(player))
		return false
	end
	mostrar(player)
	return false
end
cmd:separator(" ")
cmd:register()

-- para a Cyclopedia e outros sistemas
function folgaotProficienciaMelhor(player)
	local melhor
	for id, p in pairs(carregar(player:getGuid())) do
		if not melhor or p.exp > melhor[3] then
			melhor = {ItemType(id):getName(), nivelDe(p.exp), p.exp}
		end
	end
	return melhor
end
