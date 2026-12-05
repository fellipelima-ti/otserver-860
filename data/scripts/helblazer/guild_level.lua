--[[
	FolgaOt - nivel de guild

	Cada monstro morto da pontos para a guild de quem bateu nele (uma vez por guild por monstro): experiencia do
	monstro / 50 (no minimo 1). Com os pontos a guild sobe de nivel (1 a 10) e todos os membros ganham experiencia a
	mais: nivel 2 = +1%, ... nivel 10 = +9%. Sobe de nivel com anuncio para os membros online.
	!guild   mostra o nivel, os pontos e quanto falta. Ranking no site (Comunidade > Guerras de guild).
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

local cmd = TalkAction("!guild")
function cmd.onSay(player, words, param)
	local g = player:getGuild()
	if not g then
		player:sendCancelMessage("Voce nao esta numa guild.")
		return false
	end
	local d = dados[g:getId()] or {pontos = 0, nivel = 1}
	local prox = G.niveis[d.nivel + 1]
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Guild] %s: nivel %d (+%d%% de experiencia para os membros), %d pontos%s. Cada monstro morto pelos membros da pontos.",
		g:getName(), d.nivel, d.nivel - 1, d.pontos, prox and string.format(", faltam %d para o nivel %d", prox - d.pontos, d.nivel + 1) or " (nivel maximo)"))
	return false
end
cmd:register()
