--[[
	FolgaOt - Passe de temporada (uma temporada por mes)
	  !passe           mostra o seu nivel, os pontos e as recompensas
	  !passe coletar   pega todas as recompensas liberadas (as VIP so com VIP ativo; ficam guardadas ate o fim do mes)
	30 niveis, 100 pontos por nivel. Pontos: missao do dia, recompensa diaria, bosses, invasoes, Lua Vermelha,
	torneio da arena e monstros mortos (1 ponto a cada 25). Trilha gratis para todos e trilha VIP (FolgaCoins e mais).
	Outros scripts somam pontos com folgaotPassePontos(player, pontos, motivo).
]]

PASSE = {
	niveis = 30,
	porNivel = 100,
	pontos = {missao = 60, diario = 10, boss = 15, invasao = 40, luaVermelha = 40, torneio = 30},
	mortesPorPonto = 25,
}

-- recompensas: gold (no banco), pocoes, coringas (prey), coins (FOC), expPct (% do level atual),
-- pedras (protecao do refino) e pergaminhos (transferencia do refino)
local function montar()
	local gratis, vip = {}, {}
	for n = 1, PASSE.niveis do
		local g = {gold = 5000 * n}
		if n % 3 == 0 then g.pocoes = 50 end
		if n % 5 == 0 then g.coringas = 1 end
		if n % 10 == 0 then g.expPct = 50 end
		if n == 25 then g.pergaminhos = 1 end
		gratis[n] = g
		local v = {gold = 10000 * n}
		if n % 2 == 0 then v.coringas = 1 end
		if n % 5 == 0 then v.coins = n == 30 and 5 or 3 end
		if n % 15 == 0 then v.expPct = 100 end
		if n % 4 == 0 then v.pocoes = 100 end
		if n % 10 == 0 then v.pedras = 1 end
		if n == 30 then v.pergaminhos = 1 end
		vip[n] = v
	end
	return gratis, vip
end
PASSE.gratis, PASSE.vip = montar()

local function temporada()
	return tonumber(os.date("%Y%m"))
end

local function diasRestantes()
	local d = os.date("*t")
	local fim = os.time({year = d.month == 12 and d.year + 1 or d.year, month = d.month % 12 + 1, day = 1, hour = 0})
	return math.max(0, math.ceil((fim - os.time()) / 86400))
end

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_passe` (
		`player_id` int NOT NULL, `temporada` int NOT NULL, `pontos` int NOT NULL DEFAULT 0,
		`gratis` int NOT NULL DEFAULT 0, `vip` int NOT NULL DEFAULT 0,
		PRIMARY KEY (`player_id`, `temporada`), KEY (`temporada`, `pontos`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
end

local function ler(guid)
	local r = db.storeQuery(string.format("SELECT `pontos`, `gratis`, `vip` FROM `folgaot_passe` WHERE `player_id` = %d AND `temporada` = %d", guid, temporada()))
	if not r then
		return {pontos = 0, gratis = 0, vip = 0}
	end
	local d = {pontos = result.getNumber(r, "pontos"), gratis = result.getNumber(r, "gratis"), vip = result.getNumber(r, "vip")}
	result.free(r)
	return d
end

local function nivelDe(pontos)
	return math.min(PASSE.niveis, math.floor(pontos / PASSE.porNivel))
end

function folgaotPassePontos(player, pontos, motivo)
	if not player or pontos <= 0 then
		return
	end
	local guid = player:getGuid()
	local antes = ler(guid).pontos
	db.query(string.format("INSERT INTO `folgaot_passe` (`player_id`, `temporada`, `pontos`) VALUES (%d, %d, %d) ON DUPLICATE KEY UPDATE `pontos` = `pontos` + %d",
		guid, temporada(), pontos, pontos))
	local n1, n2 = nivelDe(antes), nivelDe(antes + pontos)
	if n2 > n1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Passe] Voce chegou ao nivel %d do passe de temporada! Pegue as recompensas: !passe coletar", n2))
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE)
	elseif motivo then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Passe] +%d pontos (%s). Nivel %d, %d/%d para o proximo.",
			pontos, motivo, n2, (antes + pontos) % PASSE.porNivel, PASSE.porNivel))
	end
end

local function textoPremio(p)
	local t = {}
	if p.gold then t[#t + 1] = (p.gold >= 1000 and (p.gold / 1000) .. "k" or p.gold) .. " gold" end
	if p.pocoes then t[#t + 1] = p.pocoes .. " pocoes" end
	if p.coringas then t[#t + 1] = p.coringas .. " coringa" end
	if p.coins then t[#t + 1] = p.coins .. " FOC" end
	if p.expPct then t[#t + 1] = p.expPct .. "% de level" end
	if p.pedras then t[#t + 1] = p.pedras .. " pedra de protecao" end
	if p.pergaminhos then t[#t + 1] = p.pergaminhos .. " pergaminho de transferencia" end
	return table.concat(t, ", ")
end

local function darPremio(player, p)
	local partes = {}
	local texto = player:helblazerRecompensa(0, p.gold, p.coins, p.pocoes)
	if texto ~= "" then partes[#partes + 1] = texto end
	if p.coringas and folgaotDarCoringas then
		folgaotDarCoringas(player, p.coringas)
		partes[#partes + 1] = p.coringas .. " coringa(s) de prey"
	end
	if p.pedras and folgaotRefinoDarCargas then
		folgaotRefinoDarCargas(player, "pedra", p.pedras)
		partes[#partes + 1] = p.pedras .. " pedra(s) de protecao do refino"
	end
	if p.pergaminhos and folgaotRefinoDarCargas then
		folgaotRefinoDarCargas(player, "pergaminho", p.pergaminhos)
		partes[#partes + 1] = p.pergaminhos .. " pergaminho(s) de transferencia"
	end
	if p.expPct then
		local lv = player:getLevel()
		local exp = math.floor((getExperienceForLevel(lv + 1) - getExperienceForLevel(lv)) * p.expPct / 100)
		player:addExperience(exp, true)
		partes[#partes + 1] = exp .. " de experiencia"
	end
	return table.concat(partes, ", ")
end

local function coletar(player)
	local guid = player:getGuid()
	local d = ler(guid)
	local nivel = nivelDe(d.pontos)
	local vip = helblazerEhVip and helblazerEhVip(player)
	local pegou, faltaVip = 0, 0
	for n = 1, nivel do
		local bit = 2 ^ (n - 1)
		if math.floor(d.gratis / bit) % 2 == 0 then
			d.gratis = d.gratis + bit
			player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Passe] Nivel %d (gratis): %s.", n, darPremio(player, PASSE.gratis[n])))
			pegou = pegou + 1
		end
		if math.floor(d.vip / bit) % 2 == 0 then
			if vip then
				d.vip = d.vip + bit
				player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Passe] Nivel %d (VIP): %s.", n, darPremio(player, PASSE.vip[n])))
				pegou = pegou + 1
			else
				faltaVip = faltaVip + 1
			end
		end
	end
	db.query(string.format("UPDATE `folgaot_passe` SET `gratis` = %d, `vip` = %d WHERE `player_id` = %d AND `temporada` = %d", d.gratis, d.vip, guid, temporada()))
	if pegou > 0 then
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Passe] Voce pegou %d recompensa(s) do passe.", pegou))
	else
		player:sendCancelMessage("Nao tem recompensa nova para pegar. Suba de nivel no passe: !passe")
	end
	if faltaVip > 0 then
		player:sendTextMessage(MESSAGE_STATUS_WARNING, string.format("[Passe] %d recompensa(s) da trilha VIP esperando por voce. Com VIP ativo voce pega todas (ate o fim do mes): !vip", faltaVip))
	end
end

local cmd = TalkAction("!passe")
function cmd.onSay(player, words, param)
	local acao = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	if acao == "coletar" then
		coletar(player)
		return false
	end
	local d = ler(player:getGuid())
	local nivel = nivelDe(d.pontos)
	local linhas = {
		string.format("Passe de temporada %s - faltam %d dia(s)", os.date("%m/%Y"), diasRestantes()),
		string.format("Seu nivel: %d de %d (%d pontos%s)", nivel, PASSE.niveis, d.pontos,
			nivel < PASSE.niveis and string.format(", %d/%d para o proximo", d.pontos % PASSE.porNivel, PASSE.porNivel) or ", completo!"),
		"",
		string.format("Pontos: missao do dia %d, recompensa diaria %d, boss %d, invasao %d, Lua Vermelha %d, torneio %d, 1 a cada %d monstros.",
			PASSE.pontos.missao, PASSE.pontos.diario, PASSE.pontos.boss, PASSE.pontos.invasao, PASSE.pontos.luaVermelha, PASSE.pontos.torneio, PASSE.mortesPorPonto),
		"",
		"Nivel | Gratis | VIP   ([ok] = ja pegou, [!!] = liberado para pegar)",
	}
	for n = 1, PASSE.niveis do
		local bit = 2 ^ (n - 1)
		local function marca(mask)
			if math.floor(mask / bit) % 2 == 1 then return "[ok] " end
			return n <= nivel and "[!!] " or ""
		end
		linhas[#linhas + 1] = string.format("%2d | %s%s | %s%s", n, marca(d.gratis), textoPremio(PASSE.gratis[n]), marca(d.vip), textoPremio(PASSE.vip[n]))
	end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = "Pegar: !passe coletar. A trilha VIP precisa de VIP ativo. Todo mes comeca uma temporada nova."
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
cmd:separator(" ")
cmd:register()

-- monstros mortos: 1 ponto a cada 25 (conta para quem causou dano)
local mortes = {}
local morte = CreatureEvent("FolgaOtPasseMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if creature:getMaster() then
		return true
	end
	local vistos = {}
	for cid in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		if p and not vistos[p:getGuid()] then
			vistos[p:getGuid()] = true
			local g = p:getGuid()
			mortes[g] = (mortes[g] or 0) + 1
			if mortes[g] >= PASSE.mortesPorPonto then
				mortes[g] = 0
				folgaotPassePontos(p, 1)
			end
		end
	end
	return true
end
morte:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	if not monster:getMaster() then
		monster:registerEvent("FolgaOtPasseMorte")
	end
	return true
end
nascer:register()

local login = CreatureEvent("FolgaOtPasseLogin")
function login.onLogin(player)
	local guid = player:getGuid()
	addEvent(function(cid)
		local p = Player(cid)
		if not p then
			return
		end
		local d = ler(guid)
		local nivel = nivelDe(d.pontos)
		local vip = helblazerEhVip and helblazerEhVip(p)
		local livres = 0
		for n = 1, nivel do
			local bit = 2 ^ (n - 1)
			if math.floor(d.gratis / bit) % 2 == 0 then livres = livres + 1 end
			if vip and math.floor(d.vip / bit) % 2 == 0 then livres = livres + 1 end
		end
		if livres > 0 then
			p:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format("[Passe] Voce tem %d recompensa(s) do passe de temporada para pegar: !passe coletar", livres))
		end
	end, 6000, player:getId())
	return true
end
login:register()

local iniciar = GlobalEvent("FolgaOtPasseInstalar")
function iniciar.onStartup()
	instalar()
	return true
end
iniciar:register()
