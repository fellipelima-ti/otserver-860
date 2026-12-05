--[[
	FolgaOt - Bestiario e Charms (como no Tibia atual)

	Bestiario: cada monstro morto conta para todos que causaram dano nele. Cada monstro tem 3 etapas:
	  10% das mortes: mostra vida, experiencia e velocidade;  50%: mostra resistencias e loot;
	  100% (completo): ganha pontos de charm e pode receber um charm.
	Mortes para completar e pontos (pela experiencia do monstro):
	  ate 99 exp: 250 mortes, 15 pontos | ate 999: 500, 25 | ate 4.999: 1.000, 50 | 5.000+: 2.500, 100
	Charms: desbloqueados com pontos e colocados num monstro com bestiario completo (um charm por monstro):
	  Ferida, Chama, Veneno, Gelo, Choque, Maldicao, Divino: 10% de chance, ao atacar, de causar 5% da vida maxima
	    do monstro como dano do elemento;
	  Esquiva: 10% de chance de nao levar o golpe do monstro;  Adrenalina: 10% de chance de correr mais por 10 s ao
	  levar golpe;  Golpe Baixo: 8% de chance de critico (+50%) no monstro;  Estripar: 20% de chance de loot extra.
	No OTClient FolgaOt: janela do Bestiario (mod cliente/mods/folgaot_bestiario, opcode 205, botao no painel).
	Comandos: !bestiario [monstro], !bestiario avisos on|off (aviso a cada 10%), !charms, !charm desbloquear <charm>, !charm usar <charm> <monstro>, !charm tirar <charm>.
	Dados: tabelas folgaot_bestiario e folgaot_charms; pontos de charm no storage 48200.
]]

BESTIARIO = {opcode = 205, storagePontos = 48200, storageAvisos = 48202}
local B = BESTIARIO

local CHARMS = {
	ferida = {nome = "Ferida", custo = 300, el = COMBAT_PHYSICALDAMAGE, ef = CONST_ME_DRAWBLOOD, texto = "10% de chance de causar 5% da vida maxima do monstro como dano fisico"},
	chama = {nome = "Chama", custo = 300, el = COMBAT_FIREDAMAGE, ef = CONST_ME_HITBYFIRE, texto = "10% de chance de causar 5% da vida maxima do monstro como dano de fogo"},
	veneno = {nome = "Veneno", custo = 300, el = COMBAT_EARTHDAMAGE, ef = CONST_ME_GREEN_RINGS, texto = "10% de chance de causar 5% da vida maxima do monstro como dano de terra"},
	gelo = {nome = "Gelo", custo = 300, el = COMBAT_ICEDAMAGE, ef = CONST_ME_ICEATTACK, texto = "10% de chance de causar 5% da vida maxima do monstro como dano de gelo"},
	choque = {nome = "Choque", custo = 300, el = COMBAT_ENERGYDAMAGE, ef = CONST_ME_ENERGYHIT, texto = "10% de chance de causar 5% da vida maxima do monstro como dano de energia"},
	maldicao = {nome = "Maldicao", custo = 300, el = COMBAT_DEATHDAMAGE, ef = CONST_ME_SMALLCLOUDS, texto = "10% de chance de causar 5% da vida maxima do monstro como dano de morte"},
	divino = {nome = "Divino", custo = 300, el = COMBAT_HOLYDAMAGE, ef = CONST_ME_HOLYDAMAGE, texto = "10% de chance de causar 5% da vida maxima do monstro como dano sagrado"},
	esquiva = {nome = "Esquiva", custo = 400, texto = "10% de chance de nao levar o golpe do monstro"},
	adrenalina = {nome = "Adrenalina", custo = 500, texto = "10% de chance de correr mais rapido por 10 s ao levar golpe do monstro"},
	golpebaixo = {nome = "Golpe Baixo", custo = 600, texto = "8% de chance de critico (+50% de dano) no monstro"},
	estripar = {nome = "Estripar", custo = 800, texto = "20% de chance de o monstro dropar o loot duas vezes"},
}
local ORDEM = {"ferida", "chama", "veneno", "gelo", "choque", "maldicao", "divino", "esquiva", "adrenalina", "golpebaixo", "estripar"}

-- ------------------------------------------------------------------ banco
local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_bestiario` (
		`player_id` int NOT NULL, `monstro` varchar(64) NOT NULL, `mortes` int unsigned NOT NULL DEFAULT 0,
		PRIMARY KEY (`player_id`, `monstro`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_charms` (
		`player_id` int NOT NULL, `charm` varchar(20) NOT NULL, `monstro` varchar(64) NOT NULL DEFAULT '',
		PRIMARY KEY (`player_id`, `charm`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
end

local mortes = {}   -- [guid] = {[nome minusculo] = n}
local sujos = {}    -- [guid] = {[nome] = true} (falta gravar)
local charms = {}   -- [guid] = {[charm] = monstro minusculo ou ""}
local porMonstro = {} -- [guid] = {[monstro minusculo] = charm}

local function carregar(player)
	local guid = player:getGuid()
	mortes[guid], sujos[guid], charms[guid], porMonstro[guid] = {}, {}, {}, {}
	local r = db.storeQuery("SELECT `monstro`, `mortes` FROM `folgaot_bestiario` WHERE `player_id` = " .. guid)
	if r then
		repeat
			mortes[guid][result.getString(r, "monstro")] = result.getNumber(r, "mortes")
		until not result.next(r)
		result.free(r)
	end
	r = db.storeQuery("SELECT `charm`, `monstro` FROM `folgaot_charms` WHERE `player_id` = " .. guid)
	if r then
		repeat
			local c, m = result.getString(r, "charm"), result.getString(r, "monstro")
			if CHARMS[c] then
				charms[guid][c] = m
				if m ~= "" then
					porMonstro[guid][m] = c
				end
			end
		until not result.next(r)
		result.free(r)
	end
end

local function gravar(guid)
	local s = sujos[guid]
	if not s or not mortes[guid] then
		return
	end
	for nome in pairs(s) do
		db.asyncQuery(string.format("INSERT INTO `folgaot_bestiario` (`player_id`, `monstro`, `mortes`) VALUES (%d, %s, %d) ON DUPLICATE KEY UPDATE `mortes` = VALUES(`mortes`)",
			guid, db.escapeString(nome), mortes[guid][nome]))
	end
	sujos[guid] = {}
end

local function gravarCharm(guid, charm, monstro)
	db.asyncQuery(string.format("INSERT INTO `folgaot_charms` (`player_id`, `charm`, `monstro`) VALUES (%d, %s, %s) ON DUPLICATE KEY UPDATE `monstro` = VALUES(`monstro`)",
		guid, db.escapeString(charm), db.escapeString(monstro)))
end

-- ------------------------------------------------------------------ regras
local function meta(mt)
	local exp = mt:experience()
	if exp < 100 then
		return 250, 15
	elseif exp < 1000 then
		return 500, 25
	elseif exp < 5000 then
		return 1000, 50
	end
	return 2500, 100
end

local function conta(mt)
	return mt and not mt:isBoss() and mt:experience() > 0 and not (folgaotEhBossBosstiary and folgaotEhBossBosstiary(mt:name()))
end

local function etapa(n, total)
	if n >= total then
		return 3
	elseif n >= math.ceil(total / 2) then
		return 2
	elseif n >= math.ceil(total / 10) then
		return 1
	end
	return 0
end

local function pontos(player)
	return math.max(0, player:getStorageValue(B.storagePontos))
end

local function addPontos(player, n)
	player:setStorageValue(B.storagePontos, pontos(player) + n)
end

-- ------------------------------------------------------------------ morte de monstro: conta para quem bateu
local function contarMorte(player, mt)
	local guid = player:getGuid()
	if not mortes[guid] then
		return
	end
	local nome = mt:name():lower()
	local total, pts = meta(mt)
	local antes = mortes[guid][nome] or 0
	local agora = antes + 1
	mortes[guid][nome] = agora
	sujos[guid][nome] = true
	local e0, e1 = etapa(antes, total), etapa(agora, total)
	-- aviso de progresso a cada 10% (desliga com !bestiario avisos off)
	local passo = math.max(1, math.floor(total / 10))
	if e1 == e0 and e1 < 3 and math.floor(agora / passo) > math.floor(antes / passo) and player:getStorageValue(B.storageAvisos) ~= 0 then
		local proxima = e1 == 0 and math.ceil(total / 10) or (e1 == 1 and math.ceil(total / 2) or total)
		player:sendTextMessage(MESSAGE_STATUS_SMALL, string.format("[Bestiario] %s: %d/%d (%d%%). Proxima etapa em %d mortes.",
			mt:name(), agora, total, math.floor(agora * 100 / total), proxima - agora))
	end
	if e1 > e0 then
		if e1 == 3 then
			addPontos(player, pts)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Bestiario] Voce completou o bestiario de %s! +%d pontos de charm (total %d). Agora pode colocar um charm nele: !charms",
				mt:name(), pts, pontos(player)))
			player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			gravar(guid)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Bestiario] %s: etapa %d de 3 desbloqueada (%d/%d mortes). Veja com !bestiario %s",
				mt:name(), e1, agora, total, mt:name()))
		end
	end
end

local morte = CreatureEvent("FolgaOtBestiarioMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local mt = creature:getType()
	if not conta(mt) or creature:getMaster() then
		return true
	end
	local vistos = {}
	for cid in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		if p and not vistos[p:getGuid()] then
			vistos[p:getGuid()] = true
			contarMorte(p, mt)
		end
	end
	return true
end
morte:register()

-- ------------------------------------------------------------------ charms em combate
local function charmContra(player, monstro)
	local pm = porMonstro[player:getGuid()]
	return pm and pm[monstro:getName():lower()]
end

-- atacando o monstro
local ataque = CreatureEvent("FolgaOtCharmMonstro")
function ataque.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if not attacker or not attacker:isPlayer() or primaryType == COMBAT_HEALING or primaryDamage + secondaryDamage <= 0 then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local c = charmContra(attacker, creature)
	if not c then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local ch = CHARMS[c]
	if ch.el and math.random(100) <= 10 then
		local dano = math.max(1, math.floor(creature:getMaxHealth() * 0.05))
		local cid, mid, el, ef = attacker:getId(), creature:getId(), ch.el, ch.ef
		addEvent(function()
			local a, m = Player(cid), Monster(mid)
			if a and m then
				doTargetCombat(a, m, el, -dano, -dano, ef, ORIGIN_NONE)
			end
		end, 1)
	elseif c == "golpebaixo" and math.random(100) <= 8 then
		primaryDamage = math.floor(primaryDamage * 1.5)
		secondaryDamage = math.floor(secondaryDamage * 1.5)
		creature:getPosition():sendMagicEffect(173)
		creature:say("CRITICO!", TALKTYPE_MONSTER_SAY)
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
ataque:register()

-- levando golpe do monstro
local SUB_ADRENALINA = 48201
local defesa = CreatureEvent("FolgaOtCharmJogador")
function defesa.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if not attacker or not attacker:isMonster() or primaryType == COMBAT_HEALING or primaryDamage + secondaryDamage <= 0 then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local c = charmContra(creature, attacker)
	if c == "esquiva" and math.random(100) <= 10 then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		creature:say("Esquiva!", TALKTYPE_MONSTER_SAY)
		return 0, primaryType, 0, secondaryType
	elseif c == "adrenalina" and math.random(100) <= 10 then
		local h = Condition(CONDITION_HASTE, CONDITIONID_DEFAULT)
		h:setParameter(CONDITION_PARAM_SUBID, SUB_ADRENALINA)
		h:setParameter(CONDITION_PARAM_TICKS, 10000)
		h:setFormula(0.3, -24, 0.3, -24)
		creature:addCondition(h)
		creature:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
defesa:register()

-- loot extra (Estripar)
local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	local player = Player(corpse:getCorpseOwner())
	if not player or configManager.getNumber(configKeys.RATE_LOOT) == 0 or player:getStamina() <= 840 then
		return
	end
	if charmContra(player, monster) == "estripar" and math.random(100) <= 20 then
		for _, lootItem in ipairs(monster:getType():getLoot()) do
			corpse:createLootItem(lootItem)
		end
	end
end
loot:register(-1)

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtBestiarioMorte")
	monster:registerEvent("FolgaOtCharmMonstro")
	return true
end
nascer:register()

-- ------------------------------------------------------------------ informacoes (texto e janela)
local NOME_EL = {[COMBAT_PHYSICALDAMAGE] = "fisico", [COMBAT_FIREDAMAGE] = "fogo", [COMBAT_EARTHDAMAGE] = "terra",
	[COMBAT_ICEDAMAGE] = "gelo", [COMBAT_ENERGYDAMAGE] = "energia", [COMBAT_DEATHDAMAGE] = "morte", [COMBAT_HOLYDAMAGE] = "sagrado",
	[COMBAT_DROWNDAMAGE] = "afogamento", [COMBAT_LIFEDRAIN] = "roubo de vida", [COMBAT_MANADRAIN] = "roubo de mana"}

local function detalhe(player, nome)
	local mt = MonsterType(nome)
	if not conta(mt) then
		return nil
	end
	local guid = player:getGuid()
	local n = (mortes[guid] or {})[mt:name():lower()] or 0
	local total, pts = meta(mt)
	local e = etapa(n, total)
	local o = mt:outfit()
	local d = {nome = mt:name(), mortes = n, total = total, pontos = pts, etapa = e,
		look = {o.lookType or 0, o.lookHead or 0, o.lookBody or 0, o.lookLegs or 0, o.lookFeet or 0, o.lookAddons or 0, o.lookTypeEx and ItemType(o.lookTypeEx):getClientId() or 0},
		charm = (porMonstro[guid] or {})[mt:name():lower()]}
	if e >= 1 then
		d.vida, d.exp, d.vel = mt:maxHealth(), mt:experience(), mt:baseSpeed()
	end
	if e >= 2 then
		local el = {}
		for tipo, pct in pairs(mt:getElementList()) do
			if pct ~= 0 and NOME_EL[tipo] then
				el[#el + 1] = {NOME_EL[tipo], pct}
			end
		end
		d.el = el
		local lt = {}
		for _, l in ipairs(mt:getLoot()) do
			local it = ItemType(l.itemId)
			if it and it:getId() ~= 0 and #lt < 40 then
				lt[#lt + 1] = {it:getName(), it:getClientId(), math.floor(l.chance / 10) / 100, l.maxCount or 1}
			end
		end
		d.loot = lt
	end
	return d
end

local function lista(player, busca, pagina)
	local guid = player:getGuid()
	local itens = {}
	busca = (busca or ""):lower()
	for nome, n in pairs(mortes[guid] or {}) do
		if busca == "" or nome:find(busca, 1, true) then
			local mt = MonsterType(nome)
			if conta(mt) then
				local total = meta(mt)
				itens[#itens + 1] = {mt:name(), n, total, etapa(n, total)}
			end
		end
	end
	table.sort(itens, function(a, b) return a[1] < b[1] end)
	local por = 60
	pagina = math.max(1, tonumber(pagina) or 1)
	local fatia = {}
	for i = (pagina - 1) * por + 1, math.min(#itens, pagina * por) do
		fatia[#fatia + 1] = itens[i]
	end
	local completos = 0
	for _, it in ipairs(itens) do
		if it[4] == 3 then
			completos = completos + 1
		end
	end
	return {itens = fatia, total = #itens, pagina = pagina, porPagina = por, completos = completos, pontos = pontos(player)}
end

local function estadoCharms(player)
	local guid = player:getGuid()
	local l = {}
	for _, k in ipairs(ORDEM) do
		local ch = CHARMS[k]
		local m = (charms[guid] or {})[k]
		l[#l + 1] = {k, ch.nome, ch.custo, ch.texto, m ~= nil, m or ""}
	end
	return {charms = l, pontos = pontos(player)}
end

local function desbloquear(player, k)
	local guid = player:getGuid()
	k = (k or ""):lower():gsub("%s", "")
	local ch = CHARMS[k]
	if not ch then
		return false, "Charm desconhecido."
	end
	if charms[guid][k] ~= nil then
		return false, "Voce ja tem o charm " .. ch.nome .. "."
	end
	if pontos(player) < ch.custo then
		return false, string.format("Voce precisa de %d pontos de charm (tem %d). Complete bestiarios para ganhar pontos.", ch.custo, pontos(player))
	end
	addPontos(player, -ch.custo)
	charms[guid][k] = ""
	gravarCharm(guid, k, "")
	return true, string.format("Charm %s desbloqueado! Coloque num monstro com bestiario completo: !charm usar %s <monstro>", ch.nome, k)
end

local function usar(player, k, nome)
	local guid = player:getGuid()
	k = (k or ""):lower():gsub("%s", "")
	local ch = CHARMS[k]
	if not ch or charms[guid][k] == nil then
		return false, "Desbloqueie o charm primeiro (!charm desbloquear " .. (k ~= "" and k or "<charm>") .. ")."
	end
	local mt = MonsterType(nome or "")
	if not conta(mt) then
		return false, "Monstro desconhecido."
	end
	local m = mt:name():lower()
	local total = meta(mt)
	if ((mortes[guid] or {})[m] or 0) < total then
		return false, "Complete o bestiario de " .. mt:name() .. " primeiro."
	end
	local outro = porMonstro[guid][m]
	if outro and outro ~= k then
		return false, mt:name() .. " ja tem o charm " .. CHARMS[outro].nome .. ". Tire antes (!charm tirar " .. outro .. ")."
	end
	local antigo = charms[guid][k]
	if antigo ~= "" then
		porMonstro[guid][antigo] = nil
	end
	charms[guid][k] = m
	porMonstro[guid][m] = k
	gravarCharm(guid, k, m)
	return true, string.format("Charm %s colocado em %s.", ch.nome, mt:name())
end

local function tirar(player, k)
	local guid = player:getGuid()
	k = (k or ""):lower():gsub("%s", "")
	local m = charms[guid][k]
	if not m or m == "" then
		return false, "Esse charm nao esta em nenhum monstro."
	end
	porMonstro[guid][m] = nil
	charms[guid][k] = ""
	gravarCharm(guid, k, "")
	return true, "Charm " .. CHARMS[k].nome .. " tirado. Pode coloca-lo em outro monstro."
end

-- ------------------------------------------------------------------ janela (opcode) e comandos
local comJanela = {}
local function enviar(player, acao, dados)
	player:sendExtendedOpcode(B.opcode, json.encode({action = acao, data = dados or {}}))
end

local function responder(player, ok, msg)
	if comJanela[player:getId()] then
		enviar(player, "msg", {texto = msg, erro = not ok})
		enviar(player, "charms", estadoCharms(player))
	end
	if ok then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Charm] " .. msg)
	else
		player:sendCancelMessage(msg)
	end
end

local evento = CreatureEvent("FolgaOtBestiarioOpcode")
function evento.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= B.opcode then
		return true
	end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then
		return true
	end
	local d = type(p.data) == "table" and p.data or {}
	if p.action == "ola" then
		comJanela[player:getId()] = true
	elseif p.action == "lista" then
		enviar(player, "lista", lista(player, d.busca, d.pagina))
	elseif p.action == "detalhe" then
		enviar(player, "detalhe", detalhe(player, d.nome) or {erro = "Monstro desconhecido."})
	elseif p.action == "charms" then
		enviar(player, "charms", estadoCharms(player))
	elseif p.action == "desbloquear" then
		responder(player, desbloquear(player, d.charm))
	elseif p.action == "usar" then
		responder(player, usar(player, d.charm, d.monstro))
	elseif p.action == "tirar" then
		responder(player, tirar(player, d.charm))
	end
	return true
end
evento:register()

local login = CreatureEvent("FolgaOtBestiarioLogin")
function login.onLogin(player)
	carregar(player)
	player:registerEvent("FolgaOtBestiarioOpcode")
	player:registerEvent("FolgaOtCharmJogador")
	player:registerEvent("FolgaOtBestiarioLogout")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtBestiarioLogout")
function logout.onLogout(player)
	local guid = player:getGuid()
	gravar(guid)
	mortes[guid], sujos[guid], charms[guid], porMonstro[guid] = nil, nil, nil, nil
	comJanela[player:getId()] = nil
	return true
end
logout:register()

-- grava a cada 5 minutos (se o servidor cair, perde no maximo isso)
local salvar = GlobalEvent("FolgaOtBestiarioSalvar")
function salvar.onThink(interval)
	for guid in pairs(sujos) do
		gravar(guid)
	end
	return true
end
salvar:interval(5 * 60 * 1000)
salvar:register()

local iniciar = GlobalEvent("FolgaOtBestiarioInstalar")
function iniciar.onStartup()
	instalar()
	return true
end
iniciar:register()

local cmdB = TalkAction("!bestiario")
function cmdB.onSay(player, words, param)
	param = param:gsub("^%s+", ""):gsub("%s+$", "")
	if param == "avisos off" or param == "avisos on" then
		player:setStorageValue(B.storageAvisos, param == "avisos on" and 1 or 0)
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Bestiario] Avisos de progresso " .. (param == "avisos on" and "ligados." or "desligados (as etapas continuam avisando)."))
		return false
	end
	if param == "" then
		local l = lista(player, "", 1)
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Bestiario] %d monstros com mortes, %d completos, %d pontos de charm. Veja um: !bestiario <monstro>. Charms: !charms",
			l.total, l.completos, l.pontos))
		return false
	end
	local d = detalhe(player, param)
	if not d then
		player:sendCancelMessage("Monstro desconhecido.")
		return false
	end
	local t = {string.format("%s: %d/%d mortes (etapa %d de 3)", d.nome, d.mortes, d.total, d.etapa)}
	if d.vida then
		t[#t + 1] = string.format("vida %d, exp %d", d.vida, d.exp)
	end
	if d.el and #d.el > 0 then
		local e = {}
		for _, x in ipairs(d.el) do
			e[#e + 1] = string.format("%s %+d%%", x[1], -x[2])
		end
		t[#t + 1] = "dano recebido: " .. table.concat(e, ", ")
	end
	if d.etapa == 3 then
		t[#t + 1] = d.charm and ("charm: " .. CHARMS[d.charm].nome) or "completo (pode receber um charm)"
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Bestiario] " .. table.concat(t, " | "))
	return false
end
cmdB:separator(" ")
cmdB:register()

local cmdC = TalkAction("!charms")
function cmdC.onSay(player, words, param)
	local l = {}
	for _, c in ipairs(estadoCharms(player).charms) do
		l[#l + 1] = string.format("%s (%d pts)%s", c[2], c[3], c[5] and (c[6] ~= "" and (" em " .. c[6]) or " livre") or "")
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Charms] Voce tem %d pontos. %s. Comandos: !charm desbloquear <charm>, !charm usar <charm> <monstro>, !charm tirar <charm>.",
		pontos(player), table.concat(l, ", ")))
	return false
end
cmdC:register()

local cmdC2 = TalkAction("!charm")
function cmdC2.onSay(player, words, param)
	local a, b, c = param:match("^%s*(%S*)%s*(%S*)%s*(.-)%s*$")
	a = (a or ""):lower()
	if a == "desbloquear" then
		responder(player, desbloquear(player, b))
	elseif a == "usar" then
		responder(player, usar(player, b, c))
	elseif a == "tirar" then
		responder(player, tirar(player, b))
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Charms] !charm desbloquear <charm>, !charm usar <charm> <monstro>, !charm tirar <charm>. Lista: !charms")
	end
	return false
end
cmdC2:separator(" ")
cmdC2:register()
