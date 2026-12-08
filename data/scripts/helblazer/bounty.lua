--[[
	FolgaOt - Bounty (cabeca a premio)
	  !bounty                      lista os mais procurados
	  !bounty <nome>, <valor>      poe a cabeca de alguem a premio (minimo 50.000 gold, taxa de 10%)
	Quem matar o procurado (ultimo golpe; se foi um summon, o dono) leva tudo no banco.
	Regras contra abuso: nao vale para quem colocou o premio, mesma conta, mesmo IP, mesma guild ou mesma party;
	o alvo precisa ser level 50+. Os premios somam. O site mostra os procurados (Rankings > Procurados).
]]

BOUNTY = {
	minimo = 50000,
	taxa = 10, -- %
	levelMin = 50,
	bloquearMesmoIp = true,
}

local function fmt(n)
	local s = tostring(n):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (s:gsub("^%.", ""))
end

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_bounty` (
		`id` int NOT NULL AUTO_INCREMENT, `alvo` int NOT NULL, `quem` int NOT NULL, `valor` bigint NOT NULL,
		`criado` int NOT NULL, PRIMARY KEY (`id`), KEY (`alvo`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_bounty_pagos` (
		`id` int NOT NULL AUTO_INCREMENT, `alvo` int NOT NULL, `cacador` int NOT NULL, `valor` bigint NOT NULL,
		`quando` int NOT NULL, PRIMARY KEY (`id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
end

local function premioDe(guid)
	local r = db.storeQuery("SELECT COALESCE(SUM(`valor`), 0) AS `v` FROM `folgaot_bounty` WHERE `alvo` = " .. guid)
	if not r then
		return 0
	end
	local v = result.getNumber(r, "v")
	result.free(r)
	return v
end

local function quemColocou(guid)
	local lista = {}
	local r = db.storeQuery("SELECT DISTINCT `quem` FROM `folgaot_bounty` WHERE `alvo` = " .. guid)
	if r then
		repeat
			lista[result.getNumber(r, "quem")] = true
		until not result.next(r)
		result.free(r)
	end
	return lista
end

local function dadosDe(nome)
	local r = db.storeQuery("SELECT `id`, `name`, `level`, `account_id` FROM `players` WHERE `name` = " .. db.escapeString(nome))
	if not r then
		return nil
	end
	local d = {id = result.getNumber(r, "id"), name = result.getString(r, "name"), level = result.getNumber(r, "level"), conta = result.getNumber(r, "account_id")}
	result.free(r)
	return d
end

local function listar(player)
	local linhas = {"Mais procurados do FolgaOt (bounty):", ""}
	local r = db.storeQuery([[SELECT p.`name`, p.`level`, SUM(b.`valor`) AS `v` FROM `folgaot_bounty` b
		JOIN `players` p ON p.`id` = b.`alvo` GROUP BY b.`alvo` ORDER BY `v` DESC LIMIT 20]])
	local n = 0
	if r then
		repeat
			n = n + 1
			linhas[#linhas + 1] = string.format("%2d. %s (level %d) - %s gold", n, result.getString(r, "name"), result.getNumber(r, "level"), fmt(result.getNumber(r, "v")))
		until not result.next(r)
		result.free(r)
	end
	if n == 0 then
		linhas[#linhas + 1] = "Ninguem esta sendo procurado agora."
	end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = string.format("Colocar: !bounty nome, valor (minimo %s gold, taxa de %d%%; o alvo precisa ser level %d+).", fmt(BOUNTY.minimo), BOUNTY.taxa, BOUNTY.levelMin)
	linhas[#linhas + 1] = "Quem matar o procurado leva o premio no banco. Nao vale: quem colocou, mesma conta, mesmo IP, mesma guild ou party."
	player:showTextDialog(1950, table.concat(linhas, "\n"))
end

local cmd = TalkAction("!bounty")
function cmd.onSay(player, words, param)
	param = param:gsub("^%s+", ""):gsub("%s+$", "")
	if param == "" then
		listar(player)
		return false
	end
	local nome, valor = param:match("^(.-)%s*,%s*([%d%.k]+)$")
	if not nome then
		player:sendCancelMessage("Use: !bounty nome, valor (ex.: !bounty Fulano, 100000).")
		return false
	end
	valor = valor:lower():gsub("%.", "")
	local mult = 1
	if valor:find("k$") then
		mult = 1000
		valor = valor:gsub("k$", "")
	end
	valor = (tonumber(valor) or 0) * mult
	if valor < BOUNTY.minimo then
		player:sendCancelMessage(string.format("O premio minimo e %s gold.", fmt(BOUNTY.minimo)))
		return false
	end
	local alvo = dadosDe(nome)
	if not alvo then
		player:sendCancelMessage("Nao existe personagem com esse nome.")
		return false
	end
	if alvo.conta == player:getAccountId() then
		player:sendCancelMessage("Voce nao pode por premio em um personagem da sua conta.")
		return false
	end
	if alvo.level < BOUNTY.levelMin then
		player:sendCancelMessage(string.format("O alvo precisa ser level %d ou mais.", BOUNTY.levelMin))
		return false
	end
	local total = valor + math.floor(valor * BOUNTY.taxa / 100)
	if not player:removeTotalMoney(total) then
		player:sendCancelMessage(string.format("Voce precisa de %s gold (premio + %d%% de taxa), na mochila ou no banco.", fmt(total), BOUNTY.taxa))
		return false
	end
	db.query(string.format("INSERT INTO `folgaot_bounty` (`alvo`, `quem`, `valor`, `criado`) VALUES (%d, %d, %d, %d)", alvo.id, player:getGuid(), valor, os.time()))
	local soma = premioDe(alvo.id)
	Game.broadcastMessage(string.format("[Bounty] A cabeca de %s (level %d) esta a premio: %s gold! Quem matar leva. Veja: !bounty",
		alvo.name, alvo.level, fmt(soma)), MESSAGE_STATUS_WARNING)
	local p = Player(alvo.name)
	if p then
		p:sendTextMessage(MESSAGE_STATUS_WARNING, string.format("[Bounty] Colocaram um premio na sua cabeca! Total: %s gold. Cuidado.", fmt(soma)))
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Bounty] Premio de %s gold na cabeca de %s (pagou %s com a taxa).", fmt(valor), alvo.name, fmt(total)))
	return false
end
cmd:separator(" ")
cmd:register()

local function mesmoGrupo(a, b)
	if a:getAccountId() == b:getAccountId() or (BOUNTY.bloquearMesmoIp and a:getIp() == b:getIp()) then
		return true
	end
	local ga, gb = a:getGuild(), b:getGuild()
	if ga and gb and ga:getId() == gb:getId() then
		return true
	end
	local pa, pb = a:getParty(), b:getParty()
	if pa and pb and pa:getLeader():getId() == pb:getLeader():getId() then
		return true
	end
	return false
end

local morte = CreatureEvent("FolgaOtBountyMorte")
function morte.onDeath(player, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if folgaotEmDuelo and folgaotEmDuelo(player:getGuid()) then
		return true
	end
	local tile = Tile(player:getPosition())
	if tile and tile:hasFlag(TILESTATE_PVPZONE) then
		return true -- arena, castelo e outras areas de PvP nao contam
	end
	local premio = premioDe(player:getGuid())
	if premio <= 0 then
		return true
	end
	local cacador = killer
	if cacador and cacador:getMaster() then
		cacador = cacador:getMaster()
	end
	cacador = cacador and cacador:getPlayer() or nil
	if not cacador or cacador == player then
		return true
	end
	if quemColocou(player:getGuid())[cacador:getGuid()] or mesmoGrupo(player, cacador) then
		cacador:sendTextMessage(MESSAGE_STATUS_WARNING, "[Bounty] Voce nao pode pegar este premio (foi voce que colocou, ou e da mesma conta, IP, guild ou party).")
		return true
	end
	db.query("DELETE FROM `folgaot_bounty` WHERE `alvo` = " .. player:getGuid())
	db.query(string.format("INSERT INTO `folgaot_bounty_pagos` (`alvo`, `cacador`, `valor`, `quando`) VALUES (%d, %d, %d, %d)",
		player:getGuid(), cacador:getGuid(), premio, os.time()))
	cacador:setBankBalance(cacador:getBankBalance() + premio)
	cacador:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Bounty] Voce matou %s e ganhou o premio de %s gold (no banco)!", player:getName(), fmt(premio)))
	Game.broadcastMessage(string.format("[Bounty] %s matou o procurado %s e levou %s gold!", cacador:getName(), player:getName(), fmt(premio)), MESSAGE_STATUS_WARNING)
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(string.format(":moneybag: **%s** matou o procurado **%s** e levou %s gold de bounty!", cacador:getName(), player:getName(), fmt(premio)))
	end
	return true
end
morte:register()

local login = CreatureEvent("FolgaOtBountyLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtBountyMorte")
	local premio = premioDe(player:getGuid())
	if premio > 0 then
		player:sendTextMessage(MESSAGE_STATUS_WARNING, string.format("[Bounty] Tem um premio de %s gold na sua cabeca. Cuidado!", fmt(premio)))
	end
	return true
end
login:register()

local iniciar = GlobalEvent("FolgaOtBountyInstalar")
function iniciar.onStartup()
	instalar()
	return true
end
iniciar:register()
