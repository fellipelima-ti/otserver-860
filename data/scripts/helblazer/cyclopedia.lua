--[[
	FolgaOt - Cyclopedia de personagem (janela do OTClient FolgaOt: cliente/mods/folgaot_cyclopedia, opcode 215)
	Abas: Personagem (status, skills, tempo de jogo, banco, VIP...), Conquistas (todas, com as que faltam),
	Mortes (as ultimas 15) e Recordes (bosses, bestiario, mercado, arena).
	Sem o cliente: !cyclopedia mostra o resumo num livro.
]]

local OPCODE = 215
local LIMITE = 7000 -- bytes por mensagem (o maximo do opcode e 8190)

local function um(sql)
	local r = db.storeQuery(sql)
	if not r then
		return nil
	end
	return r
end

local function numero(sql, campo)
	local r = um(sql)
	if not r then
		return 0
	end
	local n = result.getNumber(r, campo or "n")
	result.free(r)
	return n
end

local function enviar(player, acao, dados)
	player:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = dados or {}}))
end

local SKILLS = {
	{SKILL_FIST, "Punho"}, {SKILL_CLUB, "Clava"}, {SKILL_SWORD, "Espada"}, {SKILL_AXE, "Machado"},
	{SKILL_DISTANCE, "Distancia"}, {SKILL_SHIELD, "Escudo"}, {SKILL_FISHING, "Pesca"},
}

local function personagem(player)
	local guid = player:getGuid()
	local level = player:getLevel()
	local base, prox = Game.getExperienceForLevel(level), Game.getExperienceForLevel(level + 1)
	local d = {
		nome = player:getName(),
		level = level,
		voc = player:getVocation():getName(),
		exp = player:getExperience(),
		pct = prox > base and math.floor((player:getExperience() - base) * 100 / (prox - base)) or 0,
		ml = player:getMagicLevel(),
		vida = {player:getHealth(), player:getMaxHealth()},
		mana = {player:getMana(), player:getMaxMana()},
		cap = math.floor(player:getFreeCapacity() / 100),
		vel = player:getSpeed(),
		stamina = player:getStamina(),
		soul = player:getSoul(),
		banco = player:getBankBalance(),
		cidade = player:getTown() and player:getTown():getName() or "",
		guild = player:getGuild() and player:getGuild():getName() or "",
		vip = helblazerVipDiasRestantes and helblazerVipDiasRestantes(player) or 0,
		coringas = math.max(0, player:getStorageValue(48300)),
		skills = {},
	}
	for _, s in ipairs(SKILLS) do
		d.skills[#d.skills + 1] = {s[2], player:getSkillLevel(s[1]), player:getSkillPercent(s[1])}
	end
	local r = um("SELECT `onlinetime`, `created` FROM `players` WHERE `id` = " .. guid)
	if r then
		d.online = result.getNumber(r, "onlinetime")
		d.criado = result.getNumber(r, "created")
		result.free(r)
	end
	if FOLGAOT_CONQUISTAS and folgaotConquistasDe then
		local lista, pontos, total = folgaotConquistasDe(player)
		d.conquistas = {#lista, total, pontos}
	end
	return d
end

local function recordes(player)
	local guid = player:getGuid()
	local d = {}
	local r = um("SELECT COALESCE(SUM(`mortes`), 0) AS `t`, COUNT(*) AS `n` FROM `folgaot_bosstiario` WHERE `player_id` = " .. guid)
	if r then
		d[#d + 1] = {"Bosses derrotados", string.format("%d (%d diferentes)", result.getNumber(r, "t"), result.getNumber(r, "n"))}
		result.free(r)
	end
	d[#d + 1] = {"Bestiario", string.format("%d tipos de monstro", numero("SELECT COUNT(*) AS `n` FROM `folgaot_bestiario` WHERE `player_id` = " .. guid))}
	local top = {}
	r = um("SELECT `boss`, `mortes` FROM `folgaot_bosstiario` WHERE `player_id` = " .. guid .. " ORDER BY `mortes` DESC LIMIT 5")
	if r then
		repeat
			top[#top + 1] = string.format("%s (%d)", result.getString(r, "boss"), result.getNumber(r, "mortes"))
		until not result.next(r)
		result.free(r)
	end
	if #top > 0 then
		d[#d + 1] = {"Bosses mais mortos", table.concat(top, ", ")}
	end
	r = um("SELECT COUNT(*) AS `n`, COALESCE(SUM(`received`), 0) AS `g` FROM `player_shop_sales` WHERE `currency` = 0 AND `player_id` = " .. guid)
	if r then
		d[#d + 1] = {"Vendas no Mercado (gold)", string.format("%d vendas, %d gold recebidos", result.getNumber(r, "n"), result.getNumber(r, "g"))}
		result.free(r)
	end
	r = um("SELECT `vitorias`, `derrotas` FROM `folgaot_duelos` WHERE `player_id` = " .. guid)
	if r then
		d[#d + 1] = {"Arena", string.format("%d vitorias, %d derrotas", result.getNumber(r, "vitorias"), result.getNumber(r, "derrotas"))}
		result.free(r)
	end
	local prof = folgaotProficienciaMelhor and folgaotProficienciaMelhor(player)
	if prof then
		d[#d + 1] = {"Melhor proficiencia", string.format("%s - nivel %d", prof[1], prof[2])}
	end
	d[#d + 1] = {"Mortes", tostring(numero("SELECT COUNT(*) AS `n` FROM `player_deaths` WHERE `player_id` = " .. guid))}
	d[#d + 1] = {"Recompensa diaria", string.format("%d dia(s) seguidos", folgaotDiarioSequencia and folgaotDiarioSequencia(player) or 0)}
	return d
end

local function mortes(player)
	local d = {}
	local r = um("SELECT `time`, `level`, `killed_by`, `is_player`, `mostdamage_by` FROM `player_deaths` WHERE `player_id` = "
		.. player:getGuid() .. " ORDER BY `time` DESC LIMIT 15")
	if r then
		repeat
			d[#d + 1] = {os.date("%d/%m/%Y %H:%M", result.getNumber(r, "time")), result.getNumber(r, "level"),
				result.getString(r, "killed_by"), result.getNumber(r, "is_player") == 1, result.getString(r, "mostdamage_by")}
		until not result.next(r)
		result.free(r)
	end
	return d
end

-- todas as conquistas, em partes de ate LIMITE bytes: {id, nome, grau, pontos, descricao, tem, folgaot}
local function enviarConquistas(player)
	local ids = {}
	for id in pairs(achievements) do
		ids[#ids + 1] = id
	end
	table.sort(ids, function(a, b)
		local na, nb = FOLGAOT_CONQUISTAS and FOLGAOT_CONQUISTAS[a], FOLGAOT_CONQUISTAS and FOLGAOT_CONQUISTAS[b]
		if (na ~= nil) ~= (nb ~= nil) then
			return na ~= nil
		end
		return achievements[a].name < achievements[b].name
	end)
	local partes, atual, tam = {}, {}, 0
	for _, id in ipairs(ids) do
		local a = achievements[id]
		local tem = player:getStorageValue(PlayerStorageKeys.achievementsBase + id) > 0
		local desc = (a.secret and not tem) and "(conquista secreta)" or (a.description or "")
		local e = {id, a.name, a.grade or 1, a.points or 0, desc, tem and 1 or 0, (FOLGAOT_CONQUISTAS and FOLGAOT_CONQUISTAS[id]) and 1 or 0}
		local t = #json.encode(e) + 1
		if tam + t > LIMITE and #atual > 0 then
			partes[#partes + 1] = atual
			atual, tam = {}, 0
		end
		atual[#atual + 1] = e
		tam = tam + t
	end
	if #atual > 0 then
		partes[#partes + 1] = atual
	end
	for i, p in ipairs(partes) do
		enviar(player, "conquistas", {parte = i, total = #partes, itens = p})
	end
end

local ext = CreatureEvent("FolgaOtCyclopediaOpcode")
function ext.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE then
		return
	end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then
		return
	end
	local acao = p.action
	if acao == "personagem" then
		enviar(player, "personagem", personagem(player))
	elseif acao == "recordes" then
		enviar(player, "recordes", recordes(player))
	elseif acao == "mortes" then
		enviar(player, "mortes", mortes(player))
	elseif acao == "conquistas" then
		enviarConquistas(player)
	end
end
ext:register()

local login = CreatureEvent("FolgaOtCyclopediaLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtCyclopediaOpcode")
	return true
end
login:register()

local cmd = TalkAction("!cyclopedia")
function cmd.onSay(player, words, param)
	if player:isUsingOtClient() then
		enviar(player, "abrir")
		return false
	end
	local d = personagem(player)
	local h = math.floor((d.online or 0) / 3600)
	local linhas = {
		string.format("%s - level %d %s", d.nome, d.level, d.voc),
		string.format("Experiencia: %d (%d%% para o proximo level)", d.exp, d.pct),
		string.format("Magic level %d | Vida %d/%d | Mana %d/%d", d.ml, d.vida[1], d.vida[2], d.mana[1], d.mana[2]),
		string.format("Stamina %d:%02d | Soul %d | Banco %d gold", math.floor(d.stamina / 60), d.stamina % 60, d.soul, d.banco),
		string.format("Tempo de jogo: %d h", h),
		"",
	}
	for _, s in ipairs(d.skills) do
		linhas[#linhas + 1] = string.format("%s: %d", s[1], s[2])
	end
	linhas[#linhas + 1] = ""
	for _, r in ipairs(recordes(player)) do
		linhas[#linhas + 1] = r[1] .. ": " .. r[2]
	end
	if d.conquistas then
		linhas[#linhas + 1] = string.format("Conquistas: %d de %d (%d pontos) - !conquistas", d.conquistas[1], d.conquistas[2], d.conquistas[3])
	end
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
cmd:register()
