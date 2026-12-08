--[[
	FolgaOt - guia de hunts (pagina Hunts do site)
	As hunts estao em data/lib/core/folgaot_hunts.lua (tools/gerar_guia_hunts.py).
	O servidor mede de verdade, por hunt e por dia:
	  - experiencia ganha de monstros dentro da hunt;
	  - lucro: valor do loot que cai (preco do Mercador de Loot);
	  - tempo cacando (de cada jogador, contando so enquanto mata: pausas de mais de 2 min nao contam);
	  - jogadores diferentes e monstros mortos.
	Grava a cada 5 minutos em folgaot_hunts_stats; o site calcula experiencia e lucro por hora (ultimos 30 dias).
	Na partida grava a lista (folgaot_hunts) com level, monstros, como chegar e o loot que vale mais.
]]

local PAUSA = 120 -- segundos

local acum = {} -- [indice] = {exp, lucro, segundos, mortes, jogadores = {[guid] = true}}
local sessao = {} -- [guid] = {hunt, ultimo}

function folgaotHuntDe(pos)
	for i, h in ipairs(FOLGAOT_HUNTS or {}) do
		if pos.z >= h.z0 and pos.z <= h.z1 and pos.x >= h.x0 and pos.x <= h.x1 and pos.y >= h.y0 and pos.y <= h.y1 then
			return i
		end
	end
	return nil
end

local function dados(i)
	acum[i] = acum[i] or {exp = 0, lucro = 0, segundos = 0, mortes = 0, jogadores = {}}
	return acum[i]
end

local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	if source and source:isMonster() and experiencia > 0 then
		local i = folgaotHuntDe(player:getPosition())
		if i then
			local d = dados(i)
			local g = player:getGuid()
			local agora = os.time()
			local s = sessao[g]
			if s and s.hunt == i and agora - s.ultimo <= PAUSA then
				d.segundos = d.segundos + (agora - s.ultimo)
			end
			sessao[g] = {hunt = i, ultimo = agora}
			d.exp = d.exp + experiencia
			d.jogadores[g] = true
		end
	end
	return experiencia
end
xp:register()

-- loot (depois do loot normal e da raridade)
local function valor(container)
	local total = 0
	for i = 0, container:getSize() - 1 do
		local item = container:getItem(i)
		if item then
			if item:isContainer() then
				total = total + valor(item)
			end
			total = total + (HELBLAZER_PRECOS_LOOT[item:getId()] or 0) * math.max(1, item:getCount())
			if item:getId() == 2148 then total = total + item:getCount() end -- gold coin
			if item:getId() == 2152 then total = total + item:getCount() * 100 end -- platinum coin
			if item:getId() == 2160 then total = total + item:getCount() * 10000 end -- crystal coin
		end
	end
	return total
end

local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	if not corpse or not corpse:isContainer() then
		return
	end
	local i = folgaotHuntDe(corpse:getPosition())
	if i then
		local d = dados(i)
		d.mortes = d.mortes + 1
		d.lucro = d.lucro + valor(corpse)
	end
end
loot:register(8)

local function gravar()
	local dia = tonumber(os.date("%Y%m%d"))
	for i, d in pairs(acum) do
		local n = 0
		for _ in pairs(d.jogadores) do n = n + 1 end
		db.asyncQuery(string.format([[INSERT INTO `folgaot_hunts_stats` (`hunt`, `dia`, `exp`, `lucro`, `segundos`, `mortes`, `jogadores`)
			VALUES (%s, %d, %d, %d, %d, %d, %d) ON DUPLICATE KEY UPDATE `exp` = `exp` + VALUES(`exp`), `lucro` = `lucro` + VALUES(`lucro`),
			`segundos` = `segundos` + VALUES(`segundos`), `mortes` = `mortes` + VALUES(`mortes`), `jogadores` = GREATEST(`jogadores`, VALUES(`jogadores`))]],
			db.escapeString(FOLGAOT_HUNTS[i].nome), dia, d.exp, d.lucro, d.segundos, d.mortes, n))
	end
	acum = {}
end

folgaotGuiaHuntsGravar = gravar

local salvar = GlobalEvent("FolgaOtGuiaHuntsSalvar")
function salvar.onThink(interval)
	gravar()
	return true
end
salvar:interval(5 * 60 * 1000)
salvar:register()

local fechar = GlobalEvent("FolgaOtGuiaHuntsFechar")
function fechar.onShutdown()
	gravar()
	return true
end
fechar:register()

-- lista das hunts para o site
local function melhoresLoot(monstros)
	local valores = {}
	for _, m in ipairs(monstros) do
		local mt = MonsterType(m[1])
		if mt then
			for _, l in ipairs(mt:getLoot()) do
				local preco = HELBLAZER_PRECOS_LOOT[l.itemId] or 0
				if preco >= 500 then
					valores[l.itemId] = (valores[l.itemId] or 0) + preco * (l.chance / 100000) * m[2]
				end
			end
		end
	end
	local lista = {}
	for id, v in pairs(valores) do
		lista[#lista + 1] = {id = id, v = v}
	end
	table.sort(lista, function(a, b) return a.v > b.v end)
	local nomes = {}
	for i = 1, math.min(6, #lista) do
		nomes[#nomes + 1] = string.format("%s (%d gp)", ItemType(lista[i].id):getName(), HELBLAZER_PRECOS_LOOT[lista[i].id])
	end
	return table.concat(nomes, ", ")
end

local iniciar = GlobalEvent("FolgaOtGuiaHuntsInstalar")
function iniciar.onStartup()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_hunts` (`ordem` int NOT NULL, `nome` varchar(60) NOT NULL, `tipo` varchar(10) NOT NULL,
		`level` int NOT NULL, `como` varchar(120) NOT NULL, `monstros` varchar(500) NOT NULL, `exp_monstro` varchar(300) NOT NULL,
		`loot` varchar(500) NOT NULL, PRIMARY KEY (`nome`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_hunts_stats` (`hunt` varchar(60) NOT NULL, `dia` int NOT NULL, `exp` bigint NOT NULL DEFAULT 0,
		`lucro` bigint NOT NULL DEFAULT 0, `segundos` int NOT NULL DEFAULT 0, `mortes` int NOT NULL DEFAULT 0, `jogadores` int NOT NULL DEFAULT 0,
		PRIMARY KEY (`hunt`, `dia`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	db.query("DELETE FROM `folgaot_hunts`")
	for i, h in ipairs(FOLGAOT_HUNTS or {}) do
		local nomes, exps = {}, {}
		for j, m in ipairs(h.monstros) do
			if j <= 6 then
				nomes[#nomes + 1] = m[1]
				local mt = MonsterType(m[1])
				if mt then
					exps[#exps + 1] = string.format("%s %d", m[1], mt:getExperience())
				end
			end
		end
		db.query(string.format("INSERT INTO `folgaot_hunts` VALUES (%d, %s, %s, %d, %s, %s, %s, %s)", i, db.escapeString(h.nome),
			db.escapeString(h.tipo), h.level, db.escapeString(h.como), db.escapeString(table.concat(nomes, ", ")),
			db.escapeString(table.concat(exps, ", ")), db.escapeString(melhoresLoot(h.monstros))))
	end
	return true
end
iniciar:register()
