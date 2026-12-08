--[[
	FolgaOt - Guerra pelo Castelo (semanal, guilds)
	  !castelo          dono do castelo, bonus e proxima guerra
	  !castelo entrar   (membro de guild, level 100+, sem battle) entra no castelo durante a guerra
	  !castelo sair     volta para o templo
	  /castelo          (GM) comeca a guerra agora
	Domingo as 19:00 (agenda de eventos), 30 minutos. No meio do castelo nasce o Cristal do Castelo:
	a guild que destruir o cristal passa a dominar e o cristal volta inteiro (agora a guild dona defende;
	ela nao consegue bater no proprio cristal). Quem estiver dominando quando o tempo acabar fica com o castelo
	ate a proxima guerra. Bonus da guild dona: +10% de experiencia para todos os membros.
	O castelo e area de PvP: quem morre la nao perde nada. Fica numa area vazia do mapa (x 1450 a 1490, y 1000 a 1030).
]]

CASTELO = {
	de = {x = 1450, y = 1000}, ate = {x = 1490, y = 1030}, z = 7,
	piso = 406,
	parede = 1515,
	tapete = 1798,
	paredeH = 1049, paredeV = 1050, paredeCanto = 1051,
	cristal = Position(1470, 1010, 7),
	entrada = Position(1470, 1027, 7),
	minutos = 30,
	levelMin = 100,
	bonusExp = 10, -- %
}
local C = CASTELO
local guerra = nil -- {fim = os.time, dominando = guildId, cristal = cid}
local dono = nil -- {guild = id, nome = "", desde = os.time}

local function naArea(pos)
	return pos.z == C.z and pos.x >= C.de.x and pos.x <= C.ate.x and pos.y >= C.de.y and pos.y <= C.ate.y
end

local function anunciar(texto)
	Game.broadcastMessage("[Castelo] " .. texto, MESSAGE_STATUS_WARNING)
end

local function nomeGuild(id)
	local r = id and db.storeQuery("SELECT `name` FROM `guilds` WHERE `id` = " .. id)
	if not r then
		return nil
	end
	local n = result.getString(r, "name")
	result.free(r)
	return n
end

local function gravarDono()
	db.query("DELETE FROM `folgaot_castelo`")
	if dono then
		db.query(string.format("INSERT INTO `folgaot_castelo` (`guild_id`, `desde`) VALUES (%d, %d)", dono.guild, dono.desde))
	end
	db.query(string.format("REPLACE INTO `folgaot_hoje` (`chave`, `valor`) VALUES ('castelo', %s)", db.escapeString(dono and dono.nome or "")))
end

function folgaotDonoCastelo()
	return dono and dono.guild or nil
end

local function construir()
	local centro = C.cristal
	for x = C.de.x, C.ate.x do
		for y = C.de.y, C.ate.y do
			local pos = Position(x, y, C.z)
			local tile = Game.createTile(pos)
			if tile and not tile:getGround() then
				Game.createItem(C.piso, 1, pos)
				local borda = x == C.de.x or x == C.ate.x or y == C.de.y or y == C.ate.y
				local portao = y == C.ate.y and math.abs(x - centro.x) <= 1
				-- muralha interna em volta do cristal, com 4 passagens
				local dx, dy = math.abs(x - centro.x), math.abs(y - centro.y)
				local muralha = (math.max(dx, dy) == 6) and dx > 1 and dy > 1
				if borda and not portao then
					local h = y == C.de.y or y == C.ate.y
					local v = x == C.de.x or x == C.ate.x
					Game.createItem(h and v and C.paredeCanto or (h and C.paredeH or C.paredeV), 1, pos)
				elseif muralha then
					Game.createItem(C.parede, 1, pos)
				elseif dx <= 1 and y > centro.y and y < C.ate.y then
					Game.createItem(C.tapete, 1, pos) -- caminho do portao ate o cristal
				end
			end
			tile = Tile(pos)
			if tile then
				tile:setFlag(TILESTATE_PVPZONE)
			end
		end
	end
end

local function tirarTodos()
	for _, p in ipairs(Game.getPlayers()) do
		if naArea(p:getPosition()) then
			p:teleportTo(p:getTown():getTemplePosition())
			p:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		end
	end
end

local function nascerCristal()
	local m = Game.createMonster("Cristal do Castelo", C.cristal, false, true)
	if m then
		m:registerEvent("FolgaOtCasteloCristal")
		m:registerEvent("FolgaOtCasteloCristalDano")
		guerra.cristal = m:getId()
	end
end

local function terminar()
	if not guerra then
		return
	end
	local c = guerra.cristal and Creature(guerra.cristal)
	if c then
		c:remove()
	end
	local venceu = guerra.dominando
	guerra = nil
	tirarTodos()
	if venceu then
		dono = {guild = venceu, nome = nomeGuild(venceu) or "?", desde = os.time()}
		gravarDono()
		anunciar(string.format("A guerra acabou! A guild %s e a dona do castelo ate a proxima guerra: +%d%% de experiencia para os membros!", dono.nome, C.bonusExp))
		if folgaotAvisoDiscord then
			folgaotAvisoDiscord(string.format(":european_castle: A guild **%s** conquistou o castelo do FolgaOt!", dono.nome))
		end
	else
		anunciar("A guerra acabou sem nenhuma guild dominar o cristal." .. (dono and (" O castelo continua com " .. dono.nome .. ".") or ""))
	end
end

folgaotTerminarCastelo = function() terminar() end

function folgaotIniciarCastelo()
	if guerra then
		return false, "A guerra pelo castelo ja esta acontecendo."
	end
	tirarTodos()
	guerra = {fim = os.time() + C.minutos * 60, dominando = dono and dono.guild or nil}
	nascerCristal()
	anunciar(string.format("A GUERRA PELO CASTELO COMECOU! %d minutos. Membros de guild level %d+: !castelo entrar. A guild que destruir o cristal domina; quem dominar no fim fica com o castelo (+%d%% de experiencia).",
		C.minutos, C.levelMin, C.bonusExp))
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(":crossed_swords: A **guerra pelo castelo** comecou! " .. C.minutos .. " minutos.")
	end
	addEvent(terminar, C.minutos * 60 * 1000)
	for _, min in ipairs({10, 5, 1}) do
		if C.minutos > min then
			addEvent(function()
				if guerra then
					anunciar(string.format("Faltam %d minuto(s) para acabar a guerra! Dominando agora: %s.", min, nomeGuild(guerra.dominando) or "ninguem"))
				end
			end, (C.minutos - min) * 60 * 1000)
		end
	end
	return true, "Guerra pelo castelo iniciada."
end

-- o cristal: a guild dona nao bate nele; quem nao tem guild tambem nao
local dano = CreatureEvent("FolgaOtCasteloCristalDano")
function dano.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	local p = attacker
	if p and p:getMaster() then
		p = p:getMaster()
	end
	p = p and p:getPlayer()
	local g = p and p:getGuild()
	if not g or not guerra or g:getId() == guerra.dominando then
		return 0, primaryType, 0, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
dano:register()

local morte = CreatureEvent("FolgaOtCasteloCristal")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not guerra then
		return true
	end
	local p = killer
	if p and p:getMaster() then
		p = p:getMaster()
	end
	p = p and p:getPlayer()
	local g = p and p:getGuild()
	if g then
		guerra.dominando = g:getId()
		anunciar(string.format("%s (guild %s) destruiu o cristal! A guild %s esta dominando o castelo.", p:getName(), g:getName(), g:getName()))
	end
	guerra.cristal = nil
	addEvent(function()
		if guerra then
			nascerCristal()
		end
	end, 5000)
	return true
end
morte:register()

-- bonus de experiencia da guild dona
local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	if dono and source and source:isMonster() then
		local g = player:getGuild()
		if g and g:getId() == dono.guild then
			return experiencia * (1 + C.bonusExp / 100)
		end
	end
	return experiencia
end
xp:register()

local cmd = TalkAction("!castelo")
function cmd.onSay(player, words, param)
	local acao = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	if acao == "entrar" then
		if not guerra then
			player:sendCancelMessage("A guerra pelo castelo nao esta acontecendo. Ela e todo domingo as 19:00 (!agenda).")
			return false
		end
		if not player:getGuild() then
			player:sendCancelMessage("So membros de guild podem entrar no castelo.")
			return false
		end
		if player:getLevel() < C.levelMin then
			player:sendCancelMessage(string.format("Precisa de level %d para entrar no castelo.", C.levelMin))
			return false
		end
		if player:isPzLocked() or player:getCondition(CONDITION_INFIGHT) then
			player:sendCancelMessage("Saia do battle antes de entrar no castelo.")
			return false
		end
		player:teleportTo(C.entrada)
		C.entrada:sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Castelo] Destrua o cristal no meio do castelo (ou defenda, se a sua guild estiver dominando). Quem morre aqui nao perde nada. Sair: !castelo sair")
	elseif acao == "sair" then
		if not naArea(player:getPosition()) then
			player:sendCancelMessage("Voce nao esta no castelo.")
			return false
		end
		if player:isPzLocked() then
			player:sendCancelMessage("Espere o battle acabar para sair.")
			return false
		end
		player:teleportTo(player:getTown():getTemplePosition())
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	else
		local texto = dono and string.format("Dono do castelo: guild %s (desde %s), +%d%% de experiencia para os membros.", dono.nome, os.date("%d/%m", dono.desde), C.bonusExp)
			or "O castelo ainda nao tem dono."
		if guerra then
			texto = texto .. string.format(" GUERRA ACONTECENDO: faltam %d min, dominando: %s. Entrar: !castelo entrar",
				math.ceil((guerra.fim - os.time()) / 60), nomeGuild(guerra.dominando) or "ninguem")
		else
			texto = texto .. " Guerra pelo castelo: todo domingo as 19:00."
		end
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Castelo] " .. texto)
	end
	return false
end
cmd:separator(" ")
cmd:register()

local gm = TalkAction("/castelo")
function gm.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	if param:lower():find("parar") then
		terminar()
		return false
	end
	local _, msg = folgaotIniciarCastelo()
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Castelo] " .. msg)
	return false
end
gm:separator(" ")
gm:register()

local iniciar = GlobalEvent("FolgaOtCasteloInstalar")
function iniciar.onStartup()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_castelo` (`guild_id` int NOT NULL, `desde` int NOT NULL DEFAULT 0)
		ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	local r = db.storeQuery("SELECT `guild_id`, `desde` FROM `folgaot_castelo` LIMIT 1")
	if r then
		local id = result.getNumber(r, "guild_id")
		local desde = result.getNumber(r, "desde")
		result.free(r)
		local nome = nomeGuild(id)
		if nome then
			dono = {guild = id, nome = nome, desde = desde}
		end
	end
	construir()
	addEvent(gravarDono, 5000) -- depois da agenda criar a tabela folgaot_hoje
	return true
end
iniciar:register()
