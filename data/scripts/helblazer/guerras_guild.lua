--[[
	FolgaOt - guerras de guild (declaradas e aceitas no site: pagina Guerras de guild)

	Tabelas do TFS: guild_wars (status 0 convite, 1 ativa, 2 recusada, 3 cancelada, 4 terminada) e guildwar_kills
	(as mortes ja sao gravadas por data/creaturescripts/scripts/playerdeath.lua). Extra: folgaot_guerras (limite de
	mortes, prazo em dias e se ja foi anunciada).
	A cada 20 segundos: guerra recem-aceita e anunciada e entra em vigor na hora para quem esta online
	(Player:reloadWarList, metodo do FolgaOt no C++); guerra que chegou no limite de mortes ou no prazo termina, com
	anuncio do vencedor. Na guerra, os membros das duas guilds podem se atacar sem pegar skull.
	!guerra   placar das guerras da sua guild
]]

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_guerras` (
		`war_id` int NOT NULL, `frags` int NOT NULL DEFAULT 50, `dias` int NOT NULL DEFAULT 7,
		`avisada` tinyint NOT NULL DEFAULT 0, PRIMARY KEY (`war_id`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
	-- City War (city_war.lua): tipo 'arena' e duracao em minutos
	db.query("ALTER TABLE `folgaot_guerras` ADD COLUMN IF NOT EXISTS `tipo` varchar(10) NOT NULL DEFAULT 'aberta'")
	db.query("ALTER TABLE `folgaot_guerras` ADD COLUMN IF NOT EXISTS `minutos` int NOT NULL DEFAULT 0")
	-- convites com mais de 3 dias expiram (o startup.lua do TFS apagava todos a cada reinicio)
	db.query("DELETE FROM `guild_wars` WHERE `status` = 0 AND `started` < " .. (os.time() - 3 * 86400))
end

local function recarregar(...)
	if not Player.reloadWarList then
		return
	end
	local ids = {}
	for _, g in ipairs({...}) do ids[g] = true end
	for _, p in ipairs(Game.getPlayers()) do
		local g = p:getGuild()
		if g and ids[g:getId()] then
			p:reloadWarList()
		end
	end
end

local function avisarGuilds(texto, g1, g2)
	for _, p in ipairs(Game.getPlayers()) do
		local g = p:getGuild()
		if g and (g:getId() == g1 or g:getId() == g2) then
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, texto)
		end
	end
end

local function placar(warId, g1, g2)
	local a, b = 0, 0
	local r = db.storeQuery("SELECT `killerguild`, COUNT(*) AS `n` FROM `guildwar_kills` WHERE `warid` = " .. warId .. " GROUP BY `killerguild`")
	if r then
		repeat
			local g, n = result.getNumber(r, "killerguild"), result.getNumber(r, "n")
			if g == g1 then a = n elseif g == g2 then b = n end
		until not result.next(r)
		result.free(r)
	end
	return a, b
end

local function terminar(w, a, b, motivo)
	db.query(string.format("UPDATE `guild_wars` SET `status` = 4, `ended` = %d WHERE `id` = %d", os.time(), w.id))
	recarregar(w.g1, w.g2)
	if w.tipo == "arena" and folgaotCityWarFim then
		folgaotCityWarFim(w.id)
	end
	local res
	if a == b then
		res = string.format("empate em %d x %d", a, b)
	else
		res = string.format("vitoria de %s, %d x %d", a > b and w.n1 or w.n2, math.max(a, b), math.min(a, b))
	end
	Game.broadcastMessage(string.format("[%s] Acabou a guerra %s x %s (%s): %s.", w.tipo == "arena" and "City War" or "Guerra", w.n1, w.n2, motivo, res), MESSAGE_EVENT_ADVANCE)
end

local verificar = GlobalEvent("FolgaOtGuerras")
function verificar.onThink(interval)
	local r = db.storeQuery([[SELECT w.`id`, w.`guild1`, w.`guild2`, w.`name1`, w.`name2`, w.`started`,
		COALESCE(f.`frags`, 50) AS `frags`, COALESCE(f.`dias`, 7) AS `dias`, COALESCE(f.`avisada`, 0) AS `avisada`,
		COALESCE(f.`tipo`, 'aberta') AS `tipo`, COALESCE(f.`minutos`, 0) AS `minutos`
		FROM `guild_wars` w LEFT JOIN `folgaot_guerras` f ON f.`war_id` = w.`id` WHERE w.`status` = 1 AND w.`ended` = 0]])
	local lista = {}
	if r then
		repeat
			lista[#lista + 1] = {id = result.getNumber(r, "id"), g1 = result.getNumber(r, "guild1"), g2 = result.getNumber(r, "guild2"),
				n1 = result.getString(r, "name1"), n2 = result.getString(r, "name2"), inicio = result.getNumber(r, "started"),
				frags = result.getNumber(r, "frags"), dias = result.getNumber(r, "dias"), avisada = result.getNumber(r, "avisada"),
				tipo = result.getString(r, "tipo"), minutos = result.getNumber(r, "minutos")}
		until not result.next(r)
		result.free(r)
	end
	for _, w in ipairs(lista) do
		local arena = w.tipo == "arena"
		if arena and folgaotCityWarInicio and not (folgaotCityWarAtiva and folgaotCityWarAtiva()) then
			folgaotCityWarInicio(w) -- tambem depois de reiniciar o servidor
		end
		if w.avisada == 0 then
			db.query(string.format("INSERT INTO `folgaot_guerras` (`war_id`, `frags`, `dias`, `avisada`) VALUES (%d, %d, %d, 1) ON DUPLICATE KEY UPDATE `avisada` = 1", w.id, w.frags, w.dias))
			recarregar(w.g1, w.g2)
			if arena then
				Game.broadcastMessage(string.format("[City War] Comecou a City War %s x %s! Membros: digitem !citywar para entrar na arena. Vence quem chegar a %d mortes em %d minutos.",
					w.n1, w.n2, w.frags, w.minutos), MESSAGE_EVENT_ADVANCE)
			else
				Game.broadcastMessage(string.format("[Guerra] Comecou a guerra %s x %s! Vence quem chegar a %d mortes (prazo de %d dias). Placar no site e com !guerra.",
					w.n1, w.n2, w.frags, w.dias), MESSAGE_EVENT_ADVANCE)
			end
		else
			local a, b = placar(w.id, w.g1, w.g2)
			if a >= w.frags or b >= w.frags then
				terminar(w, a, b, "limite de mortes")
			elseif arena and os.time() >= w.inicio + w.minutos * 60 then
				terminar(w, a, b, "fim do tempo")
			elseif not arena and w.dias > 0 and os.time() >= w.inicio + w.dias * 86400 then
				terminar(w, a, b, "fim do prazo")
			end
		end
	end
	return true
end
verificar:interval(20 * 1000)
verificar:register()

-- placar a cada morte de guerra (a morte e gravada pelo playerdeath.lua; aqui so avisa as duas guilds)
local morte = CreatureEvent("FolgaOtGuerraMorte")
function morte.onDeath(player, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local k = killer and (killer:isPlayer() and killer or (killer:getMaster() and killer:getMaster():isPlayer() and killer:getMaster()))
	if not k or not isInWar(player:getId(), k:getId()) then
		return true
	end
	local gv, gk = player:getGuild(), k:getGuild()
	local vitima, matador = player:getName(), k:getName()
	addEvent(function()
		local r = db.storeQuery(string.format("SELECT `id`, `guild1`, `guild2`, `name1`, `name2` FROM `guild_wars` WHERE `status` = 1 AND ((`guild1` = %d AND `guild2` = %d) OR (`guild1` = %d AND `guild2` = %d))",
			gk:getId(), gv:getId(), gv:getId(), gk:getId()))
		if not r then return end
		local id, g1, g2, n1, n2 = result.getNumber(r, "id"), result.getNumber(r, "guild1"), result.getNumber(r, "guild2"), result.getString(r, "name1"), result.getString(r, "name2")
		result.free(r)
		local a, b = placar(id, g1, g2)
		avisarGuilds(string.format("[Guerra] %s matou %s. Placar: %s %d x %d %s", matador, vitima, n1, a, b, n2), g1, g2)
	end, 1000)
	return true
end
morte:register()

local login = CreatureEvent("FolgaOtGuerraLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtGuerraMorte")
	return true
end
login:register()

local iniciar = GlobalEvent("FolgaOtGuerrasInstalar")
function iniciar.onStartup()
	instalar()
	return true
end
iniciar:register()

local cmd = TalkAction("!guerra")
function cmd.onSay(player, words, param)
	local g = player:getGuild()
	if not g then
		player:sendCancelMessage("Voce nao esta numa guild.")
		return false
	end
	local r = db.storeQuery(string.format([[SELECT w.`id`, w.`guild1`, w.`guild2`, w.`name1`, w.`name2`, COALESCE(f.`frags`, 50) AS `frags`
		FROM `guild_wars` w LEFT JOIN `folgaot_guerras` f ON f.`war_id` = w.`id` WHERE w.`status` = 1 AND (w.`guild1` = %d OR w.`guild2` = %d)]], g:getId(), g:getId()))
	local l = {}
	if r then
		repeat
			local id, g1, g2 = result.getNumber(r, "id"), result.getNumber(r, "guild1"), result.getNumber(r, "guild2")
			local a, b = placar(id, g1, g2)
			l[#l + 1] = string.format("%s %d x %d %s (ate %d)", result.getString(r, "name1"), a, b, result.getString(r, "name2"), result.getNumber(r, "frags"))
		until not result.next(r)
		result.free(r)
	end
	if #l == 0 then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Guerra] A sua guild nao esta em guerra. O lider declara guerra no site (Comunidade > Guerras de guild).")
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Guerra] " .. table.concat(l, " | "))
	end
	return false
end
cmd:register()
