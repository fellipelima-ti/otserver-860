--[[
	FolgaOt - Boosted Boss (como no Tibia atual) e ranking semanal de bosses

	Boosted Boss: todo dia um boss do Bosstiary (sorteado entre os que os jogadores ja mataram no servidor) fica em destaque:
	  - conta 2 mortes no Bosstiary;
	  - o dono do corpo sempre recebe o loot duas vezes;
	  - vale 3 pontos no ranking da semana.
	Ranking da semana: cada boss morto (do Bosstiary) da 1 ponto a quem causou dano; o Boosted Boss e o Boss do dia
	(salas do FolgaOt) dao 3. Na virada da semana (segunda 00:00) os 3 primeiros ganham FolgaCoins
	(BOSS_SEMANA.premios) e o resultado sai no servidor e no Discord.
	Comandos: !boosted (mostra tambem o Boosted Boss), !bosses semana (ranking).
	Site: Rankings do FolgaOt > Bosses da semana. Dados: tabelas folgaot_boss_semana e folgaot_boss_semana_premio.
]]

BOSS_SEMANA = {
	premios = {30, 20, 10},   -- FolgaCoins para o 1o, 2o e 3o
	pontosBoosted = 3,
}

db.query([[CREATE TABLE IF NOT EXISTS `folgaot_boss_semana` (
	`semana` int NOT NULL, `player_id` int NOT NULL,
	`pontos` int NOT NULL DEFAULT 0, `mortes` int NOT NULL DEFAULT 0,
	PRIMARY KEY (`semana`, `player_id`), KEY `semana_pontos` (`semana`, `pontos`),
	FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
db.query([[CREATE TABLE IF NOT EXISTS `folgaot_boss_semana_premio` (
	`semana` int NOT NULL, `quando` bigint NOT NULL, PRIMARY KEY (`semana`)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])

-- semana no formato AAAASS (segunda a domingo)
function folgaotSemana(t)
	return tonumber(os.date("%Y%W", t or os.time()))
end

-- ------------------------------------------------------------------ Boosted Boss
local candidatos, candidatosDia = nil, nil
local function listaCandidatos()
	local dia = helblazerDia()
	if candidatos and candidatosDia == dia then
		return candidatos
	end
	candidatos, candidatosDia = {}, dia
	local r = db.storeQuery("SELECT DISTINCT `boss` FROM `folgaot_bosstiario` ORDER BY `boss`")
	if r then
		repeat
			local nome = result.getString(r, "boss")
			if folgaotEhBossBosstiary and folgaotEhBossBosstiary(nome) and MonsterType(nome) then
				candidatos[#candidatos + 1] = nome
			end
		until not result.next(r)
		result.free(r)
	end
	if #candidatos == 0 then
		for _, b in ipairs(HELBLAZER_BOSSES or {}) do
			candidatos[#candidatos + 1] = b.nome:lower()
		end
	end
	return candidatos
end

-- nome (minusculo) do Boosted Boss de hoje
function folgaotBoostedBoss()
	local l = listaCandidatos()
	if #l == 0 then
		return nil
	end
	return l[helblazerSorteio(helblazerDia() + 29, #l)]
end

function folgaotBoostedBossNome()
	local n = folgaotBoostedBoss()
	local mt = n and MonsterType(n)
	return mt and mt:name() or n
end

-- boss do dia das salas do FolgaOt
local function ehBossDoDia(nome)
	if not (helblazerBossDoDia and HELBLAZER_BOSSES) then
		return false
	end
	local b = HELBLAZER_BOSSES[helblazerBossDoDia()]
	return b and b.nome:lower() == nome
end

-- chamado pelo Bosstiary (bosstiario.lua) para cada jogador que causou dano num boss
function folgaotBossSemanaPonto(player, nome)
	nome = nome:lower()
	local pts = (nome == folgaotBoostedBoss() or ehBossDoDia(nome)) and BOSS_SEMANA.pontosBoosted or 1
	db.asyncQuery(string.format("INSERT INTO `folgaot_boss_semana` (`semana`, `player_id`, `pontos`, `mortes`) VALUES (%d, %d, %d, 1) ON DUPLICATE KEY UPDATE `pontos` = `pontos` + %d, `mortes` = `mortes` + 1",
		folgaotSemana(), player:getGuid(), pts, pts))
	return pts
end

-- loot em dobro do Boosted Boss
local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	if monster:getMaster() or monster:getName():lower() ~= folgaotBoostedBoss() then
		return
	end
	local player = Player(corpse:getCorpseOwner())
	if not player or configManager.getNumber(configKeys.RATE_LOOT) == 0 or player:getStamina() <= 840 then
		return
	end
	for _, lootItem in ipairs(monster:getType():getLoot()) do
		corpse:createLootItem(lootItem)
	end
	player:sendTextMessage(MESSAGE_LOOT, string.format("[Boosted Boss] Loot em dobro de %s!", monster:getName()))
end
loot:register(-1)

-- ------------------------------------------------------------------ ranking
local function ranking(semana, n)
	local l = {}
	local r = db.storeQuery(string.format("SELECT p.`name`, p.`account_id`, s.`pontos`, s.`mortes` FROM `folgaot_boss_semana` s INNER JOIN `players` p ON p.`id` = s.`player_id` WHERE s.`semana` = %d AND p.`group_id` <= 1 ORDER BY s.`pontos` DESC, s.`mortes` DESC LIMIT %d",
		semana, n))
	if r then
		repeat
			l[#l + 1] = {nome = result.getString(r, "name"), conta = result.getNumber(r, "account_id"),
				pontos = result.getNumber(r, "pontos"), mortes = result.getNumber(r, "mortes")}
		until not result.next(r)
		result.free(r)
	end
	return l
end

local function premiar(semana)
	local r = db.storeQuery("SELECT 1 FROM `folgaot_boss_semana_premio` WHERE `semana` = " .. semana)
	if r then
		result.free(r)
		return
	end
	db.query(string.format("INSERT INTO `folgaot_boss_semana_premio` (`semana`, `quando`) VALUES (%d, %d)", semana, os.time()))
	local top = ranking(semana, #BOSS_SEMANA.premios)
	if #top == 0 then
		return
	end
	local partes = {}
	for i, t in ipairs(top) do
		local foc = BOSS_SEMANA.premios[i]
		if Loja and Loja.addCoins then
			Loja.addCoins(t.conta, foc)
		end
		partes[#partes + 1] = string.format("%do %s (%d pontos, +%d FOC)", i, t.nome, t.pontos, foc)
	end
	local texto = "[Bosses da semana] Resultado: " .. table.concat(partes, ", ") .. ". Nova semana valendo: !bosses semana"
	Game.broadcastMessage(texto, MESSAGE_EVENT_ADVANCE)
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(texto)
	end
end

-- confere a semana passada ao ligar e a cada 10 minutos
local ciclo = GlobalEvent("FolgaOtBossSemana")
function ciclo.onThink(interval)
	premiar(folgaotSemana(os.time() - 7 * 86400))
	return true
end
ciclo:interval(10 * 60 * 1000)
ciclo:register()

function folgaotBossSemanaMostrar(player)
	local semana = folgaotSemana()
	local linhas = {"Bosses da semana (segunda a domingo)", ""}
	for i, t in ipairs(ranking(semana, 10)) do
		linhas[#linhas + 1] = string.format("%2d. %s - %d pontos (%d bosses)%s", i, t.nome, t.pontos, t.mortes,
			BOSS_SEMANA.premios[i] and string.format("  [+%d FOC]", BOSS_SEMANA.premios[i]) or "")
	end
	if #linhas == 2 then
		linhas[#linhas + 1] = "Ninguem pontuou ainda. Mate bosses para entrar!"
	end
	local r = db.storeQuery(string.format("SELECT `pontos`, `mortes` FROM `folgaot_boss_semana` WHERE `semana` = %d AND `player_id` = %d", semana, player:getGuid()))
	linhas[#linhas + 1] = ""
	if r then
		linhas[#linhas + 1] = string.format("Voce: %d pontos (%d bosses).", result.getNumber(r, "pontos"), result.getNumber(r, "mortes"))
		result.free(r)
	else
		linhas[#linhas + 1] = "Voce ainda nao pontuou esta semana."
	end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = string.format("Cada boss do Bosstiary vale 1 ponto; o Boosted Boss de hoje (%s) e o Boss do dia valem %d.",
		folgaotBoostedBossNome() or "-", BOSS_SEMANA.pontosBoosted)
	linhas[#linhas + 1] = string.format("Premio na segunda 00:00: %d / %d / %d FolgaCoins para o 1o, 2o e 3o.", BOSS_SEMANA.premios[1], BOSS_SEMANA.premios[2], BOSS_SEMANA.premios[3])
	player:showTextDialog(1950, table.concat(linhas, "\n"))
end
