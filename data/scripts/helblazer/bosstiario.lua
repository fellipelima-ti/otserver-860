--[[
	FolgaOt - Bosstiary (como no Tibia atual)

	Cada boss morto conta para todos que causaram dano nele. Os bosses tem 3 classes (lista em
	data/lib/core/helblazer_bosstiario.lua, gerada por tools/gerar_bosstiario.py, mais os bosses das salas do FolgaOt):
	  Bane:    25 / 100 / 300 mortes  ->  5 / 15 / 30 pontos   (Prowess, Expertise, Mastery)
	  Archfoe:  5 /  20 /  60 mortes  -> 10 / 30 / 60 pontos
	  Nemesis:  1 /   3 /   5 mortes  -> 10 / 30 / 60 pontos
	O Boss do dia conta 2 mortes.
	Pontos de boss: cada 100 pontos dao +1% de chance (ate 50%) de o boss dropar o loot duas vezes para o dono do corpo.
	No OTClient FolgaOt: aba Bosses na janela do Bestiario (opcode 205). Comando: !bosstiary [boss].
	Dados: tabela folgaot_bosstiario.
]]

BOSSTIARIO = {opcode = 205}
local BT = BOSSTIARIO
local CLASSES = {
	{nome = "Bane", mortes = {25, 100, 300}, pontos = {5, 15, 30}},
	{nome = "Archfoe", mortes = {5, 20, 60}, pontos = {10, 30, 60}},
	{nome = "Nemesis", mortes = {1, 3, 5}, pontos = {10, 30, 60}},
}
local NIVEIS = {[0] = "nenhum", "Prowess", "Expertise", "Mastery"}

-- [nome minusculo] = classe (1 a 3)
local lista = {}
local proprios = {} -- bosses das salas do FolgaOt que nao estao na lista do Canary
for n, c in pairs(HELBLAZER_BOSSTIARIO or {}) do
	lista[n] = c
end
for _, b in ipairs(HELBLAZER_BOSSES or {}) do
	local n = b.nome:lower()
	if not lista[n] then
		lista[n] = 2
		proprios[#proprios + 1] = n
	end
end

-- bosses de outras quests do FolgaOt (quests_cidades.lua)
function folgaotBosstiaryAdicionar(nome, c)
	lista[nome:lower()] = lista[nome:lower()] or c
end

-- o bestiario nao conta estes (bestiario.lua)
function folgaotEhBossBosstiary(nome)
	return lista[nome:lower()] ~= nil
end

local function classe(nome)
	local c = lista[nome:lower()]
	return c and CLASSES[c]
end

local function nivel(c, n)
	local l = 0
	for i = 1, 3 do
		if n >= c.mortes[i] then l = i end
	end
	return l
end

local function pontosDe(c, n)
	local p = 0
	for i = 1, nivel(c, n) do
		p = p + c.pontos[i]
	end
	return p
end

local mortes = {} -- [guid] = {[nome minusculo] = n}

local function carregar(player)
	local guid = player:getGuid()
	mortes[guid] = {}
	local r = db.storeQuery("SELECT `boss`, `mortes` FROM `folgaot_bosstiario` WHERE `player_id` = " .. guid)
	if r then
		repeat
			mortes[guid][result.getString(r, "boss")] = result.getNumber(r, "mortes")
		until not result.next(r)
		result.free(r)
	end
end

local function totalPontos(player)
	local t = 0
	for nome, n in pairs(mortes[player:getGuid()] or {}) do
		local c = classe(nome)
		if c then t = t + pontosDe(c, n) end
	end
	return t
end

function folgaotBonusBosstiary(player)
	return math.min(50, math.floor(totalPontos(player) / 100))
end

local function bossDoDia(nome)
	if not (helblazerBossDoDia and HELBLAZER_BOSSES) then
		return false
	end
	local b = HELBLAZER_BOSSES[helblazerBossDoDia()]
	return (b and b.nome:lower() == nome) or (folgaotBoostedBoss and folgaotBoostedBoss() == nome)
end

local function contar(player, mt)
	local guid = player:getGuid()
	if not mortes[guid] then
		return
	end
	local nome = mt:name():lower()
	local c = classe(nome)
	local antes = mortes[guid][nome] or 0
	local agora = antes + (bossDoDia(nome) and 2 or 1)
	mortes[guid][nome] = agora
	db.asyncQuery(string.format("INSERT INTO `folgaot_bosstiario` (`player_id`, `boss`, `mortes`) VALUES (%d, %s, %d) ON DUPLICATE KEY UPDATE `mortes` = VALUES(`mortes`)",
		guid, db.escapeString(nome), agora))
	local l0, l1 = nivel(c, antes), nivel(c, agora)
	if l1 > l0 then
		local ganhos = pontosDe(c, agora) - pontosDe(c, antes)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Bosstiary] %s: %s alcancado (%d mortes)! +%d pontos de boss (total %d, loot em dobro %d%%).",
			mt:name(), NIVEIS[l1], agora, ganhos, totalPontos(player), folgaotBonusBosstiary(player)))
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_RED)
	end
end

local morte = CreatureEvent("FolgaOtBosstiaryMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if creature:getMaster() or not classe(creature:getName()) then
		return true
	end
	local mt = creature:getType()
	local vistos = {}
	for cid in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		if p and not vistos[p:getGuid()] then
			vistos[p:getGuid()] = true
			contar(p, mt)
			if folgaotBossSemanaPonto then folgaotBossSemanaPonto(p, mt:name()) end
			if folgaotPassePontos then folgaotPassePontos(p, PASSE.pontos.boss, "boss " .. mt:name()) end
		end
	end
	return true
end
morte:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	if lista[monster:getName():lower()] then
		monster:registerEvent("FolgaOtBosstiaryMorte")
	end
	return true
end
nascer:register()

-- loot em dobro pelos pontos de boss
local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	if not lista[monster:getName():lower()] then
		return
	end
	local player = Player(corpse:getCorpseOwner())
	if not player or configManager.getNumber(configKeys.RATE_LOOT) == 0 then
		return
	end
	local bonus = folgaotBonusBosstiary(player)
	if bonus > 0 and math.random(100) <= bonus then
		for _, lootItem in ipairs(monster:getType():getLoot()) do
			corpse:createLootItem(lootItem)
		end
		player:sendTextMessage(MESSAGE_LOOT, string.format("[Bosstiary] Loot em dobro de %s (bonus de %d%%)!", monster:getName(), bonus))
	end
end
loot:register(-1)

-- ------------------------------------------------------------------ janela (aba Bosses) e comando
local function linha(player, nome)
	local mt = MonsterType(nome)
	local c = classe(nome)
	local n = (mortes[player:getGuid()] or {})[nome:lower()] or 0
	local l = nivel(c, n)
	local prox = c.mortes[math.min(3, l + 1)]
	return mt and mt:name() or nome, n, prox, l, c.nome
end

local function listaBosses(player, busca, pagina)
	busca = (busca or ""):lower()
	local itens = {}
	for nome in pairs(lista) do
		if (busca == "" or nome:find(busca, 1, true)) and MonsterType(nome) then
			local a, n, prox, l, cn = linha(player, nome)
			itens[#itens + 1] = {a, n, prox, l, cn}
		end
	end
	table.sort(itens, function(a, b)
		if (a[2] > 0) ~= (b[2] > 0) then return a[2] > 0 end
		return a[1] < b[1]
	end)
	local por = 60
	pagina = math.max(1, tonumber(pagina) or 1)
	local fatia = {}
	for i = (pagina - 1) * por + 1, math.min(#itens, pagina * por) do
		fatia[#fatia + 1] = itens[i]
	end
	local mestres = 0
	for _, it in ipairs(itens) do
		if it[4] == 3 then mestres = mestres + 1 end
	end
	return {itens = fatia, total = #itens, pagina = pagina, porPagina = por, mestres = mestres, pontos = totalPontos(player), bonus = folgaotBonusBosstiary(player)}
end

local function detalheBoss(player, nome)
	local mt = MonsterType(nome)
	if not mt or not classe(mt:name()) then
		return nil
	end
	local c = classe(mt:name())
	local a, n, prox, l = linha(player, mt:name())
	local o = mt:outfit()
	local d = {nome = a, mortes = n, nivel = l, nivelNome = NIVEIS[l], classe = c.nome, metas = c.mortes, pts = c.pontos,
		pontos = pontosDe(c, n), doDia = bossDoDia(mt:name():lower()),
		look = {o.lookType or 0, o.lookHead or 0, o.lookBody or 0, o.lookLegs or 0, o.lookFeet or 0, o.lookAddons or 0}}
	if n > 0 then
		d.vida, d.exp = mt:maxHealth(), mt:experience()
		local lt = {}
		for _, x in ipairs(mt:getLoot()) do
			local it = ItemType(x.itemId)
			if it and it:getId() ~= 0 and #lt < 40 then
				lt[#lt + 1] = {it:getName(), it:getClientId(), math.floor(x.chance / 10) / 100, x.maxCount or 1}
			end
		end
		d.loot = lt
	end
	return d
end

local evento = CreatureEvent("FolgaOtBosstiaryOpcode")
function evento.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= BT.opcode then
		return true
	end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then
		return true
	end
	local d = type(p.data) == "table" and p.data or {}
	if p.action == "blista" then
		player:sendExtendedOpcode(BT.opcode, json.encode({action = "blista", data = listaBosses(player, d.busca, d.pagina)}))
	elseif p.action == "bdetalhe" then
		player:sendExtendedOpcode(BT.opcode, json.encode({action = "bdetalhe", data = detalheBoss(player, d.nome) or {erro = "Boss desconhecido."}}))
	elseif p.action == "cy_bosstiary" then
		-- Cyclopedia oficial (mod folgaot_bestiario): {raceId, mortes, categoria 0 bane / 1 archfoe / 2 nemesis}
		local l = {}
		local ms = mortes[player:getGuid()] or {}
		for nome, c in pairs(lista) do
			local r = FOLGAOT_RACAS_BOSS and FOLGAOT_RACAS_BOSS[nome]
			if r and MonsterType(nome) then
				l[#l + 1] = {r.r, ms[nome] or 0, c - 1}
			end
		end
		player:sendExtendedOpcode(BT.opcode, json.encode({action = "cy_bosstiary", data = {b = l, pontos = totalPontos(player)}}))
	end
	return true
end
evento:register()

local login = CreatureEvent("FolgaOtBosstiaryLogin")
function login.onLogin(player)
	carregar(player)
	player:registerEvent("FolgaOtBosstiaryOpcode")
	player:registerEvent("FolgaOtBosstiaryLogout")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtBosstiaryLogout")
function logout.onLogout(player)
	mortes[player:getGuid()] = nil
	return true
end
logout:register()

local iniciar = GlobalEvent("FolgaOtBosstiaryInstalar")
function iniciar.onStartup()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_bosstiario` (
		`player_id` int NOT NULL, `boss` varchar(64) NOT NULL, `mortes` int unsigned NOT NULL DEFAULT 0,
		PRIMARY KEY (`player_id`, `boss`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
	-- bosses proprios com muita vida viram Nemesis (os tipos de monstro so existem depois de carregados)
	for _, nome in ipairs(proprios) do
		local mt = MonsterType(nome)
		if mt and mt:maxHealth() >= 100000 then
			lista[nome] = 3
		end
	end
	local n = 0
	for _ in pairs(lista) do n = n + 1 end
	print(string.format(">> [Bosstiary] %d bosses", n))
	return true
end
iniciar:register()

local cmd = TalkAction("!bosstiary")
cmd:separator(" ")
function cmd.onSay(player, words, param)
	param = param:gsub("^%s+", ""):gsub("%s+$", "")
	if param == "" then
		local l = listaBosses(player, "", 1)
		local feitos = 0
		for _, n in pairs(mortes[player:getGuid()] or {}) do
			if n > 0 then feitos = feitos + 1 end
		end
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Bosstiary] %d de %d bosses derrotados, %d em Mastery, %d pontos de boss (loot em dobro: %d%%). Veja um: !bosstiary <boss>",
			feitos, l.total, l.mestres, l.pontos, l.bonus))
		return false
	end
	local d = detalheBoss(player, param)
	if not d then
		player:sendCancelMessage("Esse monstro nao esta no Bosstiary.")
		return false
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Bosstiary] %s (%s): %d mortes, nivel %s. Metas %d/%d/%d mortes = %d/%d/%d pontos. Pontos ganhos: %d.%s",
		d.nome, d.classe, d.mortes, d.nivelNome, d.metas[1], d.metas[2], d.metas[3], d.pts[1], d.pts[2], d.pts[3], d.pontos, d.doDia and " Boss do dia / Boosted Boss: conta 2 mortes!" or ""))
	return false
end
cmd:register()
