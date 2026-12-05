--[[
	FolgaOt - City War (guerra de guilds numa arena fechada)

	Marcada no site (Comunidade > Guerras de guild, tipo "City War"): o lider declara (limite de mortes e duracao em
	minutos) e o lider da outra guild aceita. E uma guerra do TFS (guild_wars) marcada como arena em folgaot_guerras;
	guerras_guild.lua comeca e termina (limite de mortes ou tempo).
	Durante a City War:
	  !citywar        (membro das duas guilds, sem battle) entra na arena: guild que declarou no lado oeste, a outra no leste
	  !citywar sair   volta para o templo
	  Na arena ninguem morre de verdade: quem cai volta cheio de vida para o seu lado e a morte conta no placar.
	  Fora da arena os membros das duas guilds nao podem se atacar por causa desta guerra.
	Quando acaba, todos na arena voltam para o templo. Uma City War por vez (uma arena).
	A arena e criada pelo servidor ao ligar numa area vazia do mapa (x 1400 a 1432, y 1000 a 1022, andar 7).
]]

CITY_WAR = {
	de = {x = 1400, y = 1000}, ate = {x = 1432, y = 1022}, z = 7,
	piso = 406,
	coluna = 1515,
	oeste = Position(1403, 1011, 7),
	leste = Position(1429, 1011, 7),
}
local C = CITY_WAR
local ativa = nil -- {id, g1, g2, n1, n2}

local function naArena(pos)
	return pos.z == C.z and pos.x >= C.de.x and pos.x <= C.ate.x and pos.y >= C.de.y and pos.y <= C.ate.y
end

local function noArena(p)
	return naArena(p:getPosition())
end

local function templo(p)
	p:teleportTo(p:getTown():getTemplePosition())
	p:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
end

local function ladoDe(p)
	local g = p:getGuild()
	if not ativa or not g then
		return nil
	end
	if g:getId() == ativa.g1 then
		return C.oeste
	elseif g:getId() == ativa.g2 then
		return C.leste
	end
	return nil
end

local function participantes()
	local l = {}
	for _, p in ipairs(Game.getPlayers()) do
		if noArena(p) then l[#l + 1] = p end
	end
	return l
end

-- chamado por guerras_guild.lua
function folgaotCityWarInicio(w)
	ativa = {id = w.id, g1 = w.g1, g2 = w.g2, n1 = w.n1, n2 = w.n2}
end

function folgaotCityWarFim(warId)
	if ativa and ativa.id == warId then
		ativa = nil
	end
	for _, p in ipairs(participantes()) do
		if not p:getGroup():getAccess() then
			templo(p)
			p:addHealth(p:getMaxHealth())
		end
	end
end

function folgaotCityWarAtiva()
	return ativa
end

local function placar()
	local a, b = 0, 0
	local r = db.storeQuery("SELECT `killerguild`, COUNT(*) AS `n` FROM `guildwar_kills` WHERE `warid` = " .. ativa.id .. " GROUP BY `killerguild`")
	if r then
		repeat
			local g, n = result.getNumber(r, "killerguild"), result.getNumber(r, "n")
			if g == ativa.g1 then a = n elseif g == ativa.g2 then b = n end
		until not result.next(r)
		result.free(r)
	end
	return a, b
end

-- na arena ninguem morre: volta para o seu lado e conta a morte
local morrer = CreatureEvent("FolgaOtCityWarMorte")
function morrer.onPrepareDeath(player, killer)
	if not ativa or not noArena(player) then
		return true
	end
	local k = killer and (killer:isPlayer() and killer or (killer:getMaster() and killer:getMaster():isPlayer() and killer:getMaster()))
	local gk, gv = k and k:getGuild(), player:getGuild()
	if k and gk and gv and gk:getId() ~= gv:getId() then
		db.query(string.format("INSERT INTO `guildwar_kills` (`killer`, `target`, `killerguild`, `targetguild`, `warid`, `time`) VALUES (%s, %s, %d, %d, %d, %d)",
			db.escapeString(k:getName()), db.escapeString(player:getName()), gk:getId(), gv:getId(), ativa.id, os.time()))
	end
	player:addHealth(player:getMaxHealth())
	player:addMana(player:getMaxMana())
	player:removeCondition(CONDITION_INFIGHT)
	local lado = ladoDe(player) or C.oeste
	player:teleportTo(lado)
	lado:sendMagicEffect(CONST_ME_TELEPORT)
	local a, b = placar()
	local texto = string.format("[City War] %s derrubou %s. Placar: %s %d x %d %s", k and k:getName() or "?", player:getName(), ativa.n1, a, b, ativa.n2)
	for _, p in ipairs(participantes()) do
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, texto)
	end
	return false
end
morrer:register()

-- a guerra da City War so vale dentro da arena
local combate = EventCallback
combate.onTargetCombat = function(creature, target)
	if not ativa or not creature or not target then
		return RETURNVALUE_NOERROR
	end
	local a = creature:isPlayer() and creature or (creature:getMaster() and creature:getMaster():isPlayer() and creature:getMaster())
	if not a or not target:isPlayer() then
		return RETURNVALUE_NOERROR
	end
	local ga, gt = a:getGuild(), target:getGuild()
	if not ga or not gt then
		return RETURNVALUE_NOERROR
	end
	local par = (ga:getId() == ativa.g1 and gt:getId() == ativa.g2) or (ga:getId() == ativa.g2 and gt:getId() == ativa.g1)
	if par and (not noArena(a) or not noArena(target)) then
		return RETURNVALUE_YOUMAYNOTATTACKTHISPLAYER
	end
	return RETURNVALUE_NOERROR
end
combate:register()

local login = CreatureEvent("FolgaOtCityWarLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtCityWarMorte")
	if noArena(player) and not player:getGroup():getAccess() then
		templo(player)
	end
	return true
end
login:register()

local cmd = TalkAction("!citywar")
cmd:separator(" ")
function cmd.onSay(player, words, param)
	if param == "sair" then
		if noArena(player) then
			templo(player)
		else
			player:sendCancelMessage("Voce nao esta na arena.")
		end
		return false
	end
	if not ativa then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[City War] Nenhuma City War agora. O lider da guild marca no site (Comunidade > Guerras de guild).")
		return false
	end
	local lado = ladoDe(player)
	if not lado then
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[City War] Agora: %s x %s. So membros dessas guilds entram.", ativa.n1, ativa.n2))
		return false
	end
	if player:isPzLocked() or player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
		player:sendCancelMessage("Saia de battle para entrar na arena.")
		return false
	end
	player:getPosition():sendMagicEffect(CONST_ME_POFF)
	player:teleportTo(lado)
	lado:sendMagicEffect(CONST_ME_TELEPORT)
	local a, b = placar()
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[City War] Voce entrou na arena. Placar: %s %d x %d %s. Aqui ninguem morre de verdade. Para sair: !citywar sair", ativa.n1, a, b, ativa.n2))
	return false
end
cmd:register()

-- ao ligar: a arena (piso, paredes de colunas e algumas colunas no meio para se esconder)
local iniciar = GlobalEvent("FolgaOtCityWarArena")
function iniciar.onStartup()
	for x = C.de.x, C.ate.x do
		for y = C.de.y, C.ate.y do
			local pos = Position(x, y, C.z)
			local tile = Game.createTile(pos)
			if tile and not tile:getGround() then
				Game.createItem(C.piso, 1, pos)
			end
			local borda = x == C.de.x or x == C.ate.x or y == C.de.y or y == C.ate.y
			local meio = (x - C.de.x) % 6 == 3 and (y - C.de.y) % 5 == 2 and math.abs(x - 1416) > 1
			if borda or meio then
				Game.createItem(C.coluna, 1, pos)
			end
		end
	end
	-- City War que estava rolando quando o servidor desligou
	local r = db.storeQuery([[SELECT w.`id`, w.`guild1`, w.`guild2`, w.`name1`, w.`name2` FROM `guild_wars` w
		JOIN `folgaot_guerras` f ON f.`war_id` = w.`id` WHERE w.`status` = 1 AND w.`ended` = 0 AND f.`tipo` = 'arena' LIMIT 1]])
	if r then
		folgaotCityWarInicio({id = result.getNumber(r, "id"), g1 = result.getNumber(r, "guild1"), g2 = result.getNumber(r, "guild2"),
			n1 = result.getString(r, "name1"), n2 = result.getString(r, "name2")})
		result.free(r)
	end
	print(">> [City War] arena pronta em " .. C.de.x .. "," .. C.de.y .. " ate " .. C.ate.x .. "," .. C.ate.y)
	return true
end
iniciar:register()
