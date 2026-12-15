--[[
	FolgaOt - conquistas (achievements)
	  - conquistas novas do FolgaOt (ids 501 em diante) somadas as do Tibia (data/lib/core/achievements.lua);
	  - o servidor confere level, bosses, bestiario e VIP ao entrar, ao subir de level e a cada 5 minutos;
	  - invasoes e Lua Vermelha dao a conquista na hora (folgaotDarConquista);
	  - !conquistas mostra as suas conquistas e os pontos. O site tem o ranking (Rankings do FolgaOt).
]]

local NOVAS = {
	[501] = {name = "Primeiros Passos", grade = 1, points = 1, description = "Chegou ao level 50 no FolgaOt."},
	[502] = {name = "Veterano do FolgaOt", grade = 1, points = 2, description = "Chegou ao level 200."},
	[503] = {name = "Lenda Viva", grade = 2, points = 4, description = "Chegou ao level 500."},
	[504] = {name = "Imortal", grade = 3, points = 8, description = "Chegou ao level 1000."},
	[505] = {name = "Cacador de Bosses", grade = 1, points = 2, description = "Derrotou 10 bosses."},
	[506] = {name = "Matador de Lendas", grade = 2, points = 4, description = "Derrotou 100 bosses."},
	[507] = {name = "Pesadelo dos Bosses", grade = 3, points = 8, description = "Derrotou 500 bosses."},
	[508] = {name = "Naturalista", grade = 1, points = 2, description = "Encontrou 50 tipos de monstro diferentes (bestiario)."},
	[509] = {name = "Enciclopedia Viva", grade = 2, points = 4, description = "Encontrou 200 tipos de monstro diferentes (bestiario)."},
	[510] = {name = "Defensor das Cidades", grade = 1, points = 2, description = "Ajudou a derrotar o chefe de uma invasao."},
	[511] = {name = "Heroi da Lua Vermelha", grade = 2, points = 3, description = "Ajudou a derrotar o Senhor da Lua Vermelha."},
	[512] = {name = "Bencao de Rhyves", grade = 1, points = 1, description = "Teve VIP no FolgaOt."},
	[513] = {name = "Campeao da Arena", grade = 3, points = 6, description = "Venceu o torneio semanal da arena."},
	[514] = {name = "Fiel ao FolgaOt", grade = 1, points = 2, description = "Pegou a recompensa diaria 7 dias seguidos."},
	[515] = {name = "Rotina de Ferro", grade = 2, points = 4, description = "Pegou a recompensa diaria 30 dias seguidos."},
	[516] = {name = "Aprendiz Atento", grade = 1, points = 1, description = "Terminou o tutorial (!tutorial)."},
	[517] = {name = "Comerciante", grade = 1, points = 1, description = "Vendeu um item no Mercado."},
	[518] = {name = "Magnata do Mercado", grade = 2, points = 4, description = "Fez 100 vendas no Mercado."},
	[519] = {name = "Espirito Festivo", grade = 1, points = 2, description = "Ajudou a derrotar o chefe de uma horda de evento sazonal."},
	[520] = {name = "Explorador do Bosstiary", grade = 2, points = 3, description = "Derrotou 50 bosses diferentes."},
	[521] = {name = "Mestre das Almas", grade = 1, points = 2, description = "Venceu a Soul Pit pela primeira vez."},
}
FOLGAOT_CONQUISTAS = NOVAS
for id, a in pairs(NOVAS) do
	achievements[id] = a
end

-- da a conquista (por id) sem repetir
function folgaotDarConquista(player, id)
	local chave = PlayerStorageKeys.achievementsBase + id
	if player and NOVAS[id] and player:getStorageValue(chave) <= 0 then
		player:setStorageValue(chave, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Conquista] %s! %s (+%d pontos) Veja as suas: !conquistas",
			NOVAS[id].name, NOVAS[id].description, NOVAS[id].points))
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	end
end

local function contar(sql)
	local r = db.storeQuery(sql)
	if not r then
		return 0
	end
	local n = result.getNumber(r, "n")
	result.free(r)
	return n
end

function folgaotConferirConquistas(player)
	local level = player:getLevel()
	for nivel, id in pairs({[50] = 501, [200] = 502, [500] = 503, [1000] = 504}) do
		if level >= nivel then
			folgaotDarConquista(player, id)
		end
	end
	local guid = player:getGuid()
	local bosses = contar("SELECT COALESCE(SUM(`mortes`), 0) AS `n` FROM `folgaot_bosstiario` WHERE `player_id` = " .. guid)
	for qtd, id in pairs({[10] = 505, [100] = 506, [500] = 507}) do
		if bosses >= qtd then
			folgaotDarConquista(player, id)
		end
	end
	local monstros = contar("SELECT COUNT(*) AS `n` FROM `folgaot_bestiario` WHERE `player_id` = " .. guid)
	for qtd, id in pairs({[50] = 508, [200] = 509}) do
		if monstros >= qtd then
			folgaotDarConquista(player, id)
		end
	end
	local vendas = contar("SELECT COUNT(*) AS `n` FROM `player_shop_sales` WHERE `player_id` = " .. guid)
	for qtd, id in pairs({[1] = 517, [100] = 518}) do
		if vendas >= qtd then
			folgaotDarConquista(player, id)
		end
	end
	if contar("SELECT COUNT(*) AS `n` FROM `folgaot_bosstiario` WHERE `mortes` > 0 AND `player_id` = " .. guid) >= 50 then
		folgaotDarConquista(player, 520)
	end
	if helblazerEhVip and helblazerEhVip(player) then
		folgaotDarConquista(player, 512)
	end
end

local login = CreatureEvent("FolgaOtConquistasLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtConquistasAvanco")
	addEvent(function(cid)
		local p = Player(cid)
		if p then
			folgaotConferirConquistas(p)
		end
	end, 3000, player:getId())
	return true
end
login:register()

local avanco = CreatureEvent("FolgaOtConquistasAvanco")
function avanco.onAdvance(player, skill, oldLevel, newLevel)
	if skill == SKILL_LEVEL then
		folgaotConferirConquistas(player)
	end
	return true
end
avanco:register()

local ciclo = GlobalEvent("FolgaOtConquistas")
function ciclo.onThink(interval)
	for _, p in ipairs(Game.getPlayers()) do
		folgaotConferirConquistas(p)
	end
	return true
end
ciclo:interval(5 * 60 * 1000)
ciclo:register()

-- lista e pontos (a funcao da biblioteca so percorre os ids em sequencia e pularia as do FolgaOt)
function folgaotConquistasDe(player)
	local ids, pontos, total = {}, 0, 0
	for id, a in pairs(achievements) do
		total = total + 1
		if player:getStorageValue(PlayerStorageKeys.achievementsBase + id) > 0 then
			ids[#ids + 1] = id
			pontos = pontos + (a.points or 0)
		end
	end
	table.sort(ids)
	return ids, pontos, total
end

local cmd = TalkAction("!conquistas")
function cmd.onSay(player, words, param)
	local lista, pontos, total = folgaotConquistasDe(player)
	local linhas = {string.format("Conquistas de %s: %d de %d, %d pontos", player:getName(), #lista, total, pontos), ""}
	local nossas, tibia = {}, {}
	for _, id in ipairs(lista) do
		local a = achievements[id]
		if NOVAS[id] then
			nossas[#nossas + 1] = string.format("  %s (%d) - %s", a.name, a.points, a.description)
		else
			tibia[#tibia + 1] = string.format("  %s (%d)", a.name, a.points)
		end
	end
	linhas[#linhas + 1] = "Do FolgaOt:"
	for _, l in ipairs(nossas) do linhas[#linhas + 1] = l end
	if #nossas == 0 then linhas[#linhas + 1] = "  nenhuma ainda" end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = "Do Tibia:"
	for i, l in ipairs(tibia) do
		if i > 40 then
			linhas[#linhas + 1] = string.format("  ... e mais %d", #tibia - 40)
			break
		end
		linhas[#linhas + 1] = l
	end
	if #tibia == 0 then linhas[#linhas + 1] = "  nenhuma ainda" end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = "Faltam do FolgaOt:"
	for id = 501, 600 do
		if NOVAS[id] and player:getStorageValue(PlayerStorageKeys.achievementsBase + id) <= 0 then
			linhas[#linhas + 1] = string.format("  %s - %s", NOVAS[id].name, NOVAS[id].description)
		end
	end
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
cmd:register()
