--[[
	FolgaOt - nivel de guild

	Cada monstro morto da pontos para a guild de quem bateu nele (uma vez por guild por monstro): experiencia do
	monstro / 50 (no minimo 1). Com os pontos a guild sobe de nivel (1 a 10) e todos os membros ganham experiencia a
	mais: nivel 2 = +1%, ... nivel 10 = +9%. Sobe de nivel com anuncio para os membros online.
	!guild   mostra o nivel, os pontos e quanto falta. !guild banco / depositar / sacar: cofre de gold da guild.
	 Ranking no site (Comunidade > Guerras de guild).
	Tabela folgaot_guild_level (criada sozinha).
]]

GUILD_LEVEL = {
	-- pontos para chegar em cada nivel
	niveis = {0, 1000, 3000, 7000, 15000, 30000, 55000, 90000, 140000, 200000},
}
local G = GUILD_LEVEL
local dados = {}  -- [guild id] = {pontos, nivel}
local sujos = {}

local function nivelDe(pontos)
	local n = 1
	for i, p in ipairs(G.niveis) do
		if pontos >= p then n = i end
	end
	return n
end

function folgaotGuildBonus(guildId)
	local d = dados[guildId]
	return d and (d.nivel - 1) or 0
end

local function avisar(guildId, texto)
	for _, p in ipairs(Game.getPlayers()) do
		local g = p:getGuild()
		if g and g:getId() == guildId then
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, texto)
		end
	end
end

local function somar(guild, n)
	local id = guild:getId()
	local d = dados[id]
	if not d then
		d = {pontos = 0, nivel = 1}
		dados[id] = d
	end
	d.pontos = d.pontos + n
	sujos[id] = true
	local novo = nivelDe(d.pontos)
	if novo > d.nivel then
		d.nivel = novo
		avisar(id, string.format("[Guild] A guild %s subiu para o nivel %d! Todos os membros ganham +%d%% de experiencia.", guild:getName(), novo, novo - 1))
		Game.broadcastMessage(string.format("[Guild] A guild %s chegou ao nivel %d!", guild:getName(), novo), MESSAGE_STATUS_WARNING)
	end
end

local morte = CreatureEvent("FolgaOtGuildLevelMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if creature:getMaster() then
		return true
	end
	local pts = math.max(1, math.floor(creature:getType():experience() / 50))
	local vistas = {}
	for cid in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		local g = p and p:getGuild()
		if g and not vistas[g:getId()] then
			vistas[g:getId()] = true
			somar(g, pts)
		end
	end
	return true
end
morte:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtGuildLevelMorte")
	return true
end
nascer:register()

local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	if source and source:isMonster() then
		local g = player:getGuild()
		local b = g and folgaotGuildBonus(g:getId()) or 0
		if b > 0 then
			return experiencia * (1 + b / 100)
		end
	end
	return experiencia
end
xp:register()

local function gravar()
	for id in pairs(sujos) do
		local d = dados[id]
		db.asyncQuery(string.format("INSERT INTO `folgaot_guild_level` (`guild_id`, `pontos`, `nivel`) VALUES (%d, %d, %d) ON DUPLICATE KEY UPDATE `pontos` = VALUES(`pontos`), `nivel` = VALUES(`nivel`)",
			id, d.pontos, d.nivel))
	end
	sujos = {}
end

local salvar = GlobalEvent("FolgaOtGuildLevelSalvar")
function salvar.onThink(interval)
	gravar()
	return true
end
salvar:interval(60 * 1000)
salvar:register()

local iniciar = GlobalEvent("FolgaOtGuildLevelIniciar")
function iniciar.onStartup()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_guild_level` (
		`guild_id` int NOT NULL, `pontos` bigint NOT NULL DEFAULT 0, `nivel` int NOT NULL DEFAULT 1, PRIMARY KEY (`guild_id`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
	db.query("DELETE FROM `folgaot_guild_level` WHERE `guild_id` NOT IN (SELECT `id` FROM `guilds`)")
	local r = db.storeQuery("SELECT * FROM `folgaot_guild_level`")
	if r then
		repeat
			dados[result.getNumber(r, "guild_id")] = {pontos = result.getNumber(r, "pontos"), nivel = result.getNumber(r, "nivel")}
		until not result.next(r)
		result.free(r)
	end
	return true
end
iniciar:register()

local fechar = GlobalEvent("FolgaOtGuildLevelFechar")
function fechar.onShutdown()
	gravar()
	return true
end
fechar:register()

-- ------------------------------------------------------------------ banco da guild
-- !guild banco | !guild depositar <valor> | !guild sacar <valor> (sacar: so lider e vice-lideres)
local function fmt(n)
	local s = tostring(n):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (s:gsub("^%.", ""))
end

local function instalarBanco()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_guild_banco` (`guild_id` int NOT NULL, `saldo` bigint NOT NULL DEFAULT 0,
		PRIMARY KEY (`guild_id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_guild_banco_log` (`id` int NOT NULL AUTO_INCREMENT, `guild_id` int NOT NULL,
		`player_id` int NOT NULL, `tipo` varchar(10) NOT NULL, `valor` bigint NOT NULL, `quando` int NOT NULL,
		PRIMARY KEY (`id`), KEY (`guild_id`, `id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
end

function folgaotGuildSaldo(guildId)
	local r = db.storeQuery("SELECT `saldo` FROM `folgaot_guild_banco` WHERE `guild_id` = " .. guildId)
	if not r then
		return 0
	end
	local v = result.getNumber(r, "saldo")
	result.free(r)
	return v
end

local function movimentar(guildId, player, tipo, valor)
	db.query(string.format("INSERT INTO `folgaot_guild_banco` (`guild_id`, `saldo`) VALUES (%d, %d) ON DUPLICATE KEY UPDATE `saldo` = `saldo` + %d",
		guildId, valor, valor))
	db.query(string.format("INSERT INTO `folgaot_guild_banco_log` (`guild_id`, `player_id`, `tipo`, `valor`, `quando`) VALUES (%d, %d, %s, %d, %d)",
		guildId, player:getGuid(), db.escapeString(tipo), math.abs(valor), os.time()))
end

local function valorDe(txt)
	txt = (txt or ""):lower():gsub("%.", "")
	local mult = 1
	if txt:find("kk$") then mult, txt = 1000000, txt:gsub("kk$", "")
	elseif txt:find("k$") then mult, txt = 1000, txt:gsub("k$", "") end
	return math.floor((tonumber(txt) or 0) * mult)
end

local function banco(player, g, acao, resto)
	local gid = g:getId()
	if acao == "depositar" then
		local v = valorDe(resto)
		if v <= 0 then
			player:sendCancelMessage("Use: !guild depositar 100000 (ou 100k, 1kk).")
			return
		end
		if not player:removeTotalMoney(v) then
			player:sendCancelMessage("Voce nao tem " .. fmt(v) .. " gold (mochila + banco).")
			return
		end
		movimentar(gid, player, "deposito", v)
		avisar(gid, string.format("[Banco da guild] %s depositou %s gold. Cofre: %s gold.", player:getName(), fmt(v), fmt(folgaotGuildSaldo(gid))))
	elseif acao == "sacar" then
		if player:getGuildLevel() < 2 then
			player:sendCancelMessage("So o lider e os vice-lideres podem sacar do banco da guild.")
			return
		end
		local v = valorDe(resto)
		local saldo = folgaotGuildSaldo(gid)
		if v <= 0 or v > saldo then
			player:sendCancelMessage(string.format("Use: !guild sacar <valor>. O cofre tem %s gold.", fmt(saldo)))
			return
		end
		movimentar(gid, player, "saque", -v)
		player:setBankBalance(player:getBankBalance() + v)
		avisar(gid, string.format("[Banco da guild] %s sacou %s gold (foi para o banco dele). Cofre: %s gold.", player:getName(), fmt(v), fmt(saldo - v)))
	else
		local linhas = {string.format("Banco da guild %s", g:getName()), string.format("Cofre: %s gold", fmt(folgaotGuildSaldo(gid))), "", "Ultimas movimentacoes:"}
		local r = db.storeQuery(string.format([[SELECT l.`tipo`, l.`valor`, l.`quando`, p.`name` FROM `folgaot_guild_banco_log` l
			LEFT JOIN `players` p ON p.`id` = l.`player_id` WHERE l.`guild_id` = %d ORDER BY l.`id` DESC LIMIT 15]], gid))
		local n = 0
		if r then
			repeat
				n = n + 1
				linhas[#linhas + 1] = string.format("  %s %s: %s %s gold", os.date("%d/%m %H:%M", result.getNumber(r, "quando")),
					result.getString(r, "name"), result.getString(r, "tipo"), fmt(result.getNumber(r, "valor")))
			until not result.next(r)
			result.free(r)
		end
		if n == 0 then linhas[#linhas + 1] = "  nenhuma ainda" end
		linhas[#linhas + 1] = ""
		linhas[#linhas + 1] = "Depositar (qualquer membro): !guild depositar 100k"
		linhas[#linhas + 1] = "Sacar (lider e vice-lideres): !guild sacar 100k (vai para o seu banco)"
		player:showTextDialog(1950, table.concat(linhas, "\n"))
	end
end

local iniciarBanco = GlobalEvent("FolgaOtGuildBancoInstalar")
function iniciarBanco.onStartup()
	instalarBanco()
	return true
end
iniciarBanco:register()

local cmd = TalkAction("!guild")
function cmd.onSay(player, words, param)
	local g = player:getGuild()
	if not g then
		player:sendCancelMessage("Voce nao esta numa guild.")
		return false
	end
	local acao, resto = param:lower():match("^%s*(%S+)%s*(.-)%s*$")
	if acao == "banco" or acao == "depositar" or acao == "sacar" then
		banco(player, g, acao, resto)
		return false
	end
	local d = dados[g:getId()] or {pontos = 0, nivel = 1}
	local prox = G.niveis[d.nivel + 1]
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Guild] %s: nivel %d (+%d%% de experiencia para os membros), %d pontos%s. Cada monstro morto pelos membros da pontos. Banco da guild: !guild banco",
		g:getName(), d.nivel, d.nivel - 1, d.pontos, prox and string.format(", faltam %d para o nivel %d", prox - d.pontos, d.nivel + 1) or " (nivel maximo)"))
	return false
end
cmd:separator(" ")
cmd:register()
