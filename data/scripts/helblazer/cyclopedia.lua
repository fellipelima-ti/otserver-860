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

-- ------------------------------------------------------------------ Cyclopedia oficial do cliente (aba Character)
-- O mod folgaot_cyclopedia troca os pedidos requestCharacterInfo da Cyclopedia do OTClient por cy_char e entrega
-- as respostas a ela no formato do protocolo do Tibia atual.
local function cyGeral(player)
	local level = player:getLevel()
	local base, prox = Game.getExperienceForLevel(level), Game.getExperienceForLevel(level + 1)
	local comida = player:getCondition(CONDITION_REGENERATION, CONDITIONID_DEFAULT)
	local d = {
		level = level,
		levelPercent = prox > base and math.floor((player:getExperience() - base) * 100 / (prox - base)) or 0,
		baseExpGain = 100, XpBoostPercent = 0, XpBoostBonusRemainingTime = 0,
		maxHealth = player:getMaxHealth(), mana = player:getMaxMana(), soul = player:getSoul(),
		speed = player:getSpeed(), staminaMinutes = player:getStamina(),
		regenerationCondition = comida and math.floor(comida:getTicks() / 1000) or 0,
		offlineTrainingTime = 0,
		magicLevel = player:getMagicLevel(), baseMagicLevel = player:getBaseMagicLevel(),
		magicLevelPercent = 0,
		skills = {},
	}
	local voc = player:getVocation()
	local preciso = voc:getRequiredManaSpent(player:getBaseMagicLevel() + 1)
	if preciso and preciso > 0 then
		d.magicLevelPercent = math.floor(player:getManaSpent() * 10000 / preciso)
	end
	for skill = SKILL_FIST, SKILL_FISHING do
		d.skills[#d.skills + 1] = {player:getEffectiveSkillLevel(skill), player:getSkillLevel(skill), player:getSkillPercent(skill) * 100}
	end
	return d
end

local function cyMortes(player)
	local d = {}
	local r = um("SELECT `time`, `level`, `killed_by`, `is_player`, `mostdamage_by` FROM `player_deaths` WHERE `player_id` = "
		.. player:getGuid() .. " ORDER BY `time` DESC LIMIT 23")
	if r then
		repeat
			local por, mais = result.getString(r, "killed_by"), result.getString(r, "mostdamage_by")
			local causa = string.format("Died at Level %d by %s", result.getNumber(r, "level"), por)
			if mais ~= "" and mais ~= por then
				causa = causa .. " and " .. mais
			end
			d[#d + 1] = {timestamp = result.getNumber(r, "time"), cause = causa .. "."}
		until not result.next(r)
		result.free(r)
	end
	return d
end

local function cyKills(player)
	local d = {}
	local r = um(string.format("SELECT d.`time`, d.`level`, p.`name` FROM `player_deaths` d JOIN `players` p ON p.`id` = d.`player_id` WHERE d.`is_player` = 1 AND (d.`killed_by` = %s OR d.`mostdamage_by` = %s) ORDER BY d.`time` DESC LIMIT 23",
		db.escapeString(player:getName()), db.escapeString(player:getName())))
	if r then
		repeat
			d[#d + 1] = {timestamp = result.getNumber(r, "time"), status = 0,
				description = string.format("Killed %s at Level %d.", result.getString(r, "name"), result.getNumber(r, "level"))}
		until not result.next(r)
		result.free(r)
	end
	return d
end

-- Item Summary: itens equipados, na mochila e nos depots (id do cliente, quantidade)
local function cyItens(player)
	local soma = {inventory = {}, depot = {}}
	local function somar(lista, item)
		local id = ItemType(item:getId()):getClientId()
		lista[id] = (lista[id] or 0) + math.max(1, item:getCount())
		if item:isContainer() then
			for _, dentro in ipairs(item:getItems(true) or {}) do
				local cid = ItemType(dentro:getId()):getClientId()
				lista[cid] = (lista[cid] or 0) + math.max(1, dentro:getCount())
			end
		end
	end
	for slot = 1, 10 do -- cabeca ate a municao
		local it = player:getSlotItem(slot)
		if it then
			somar(soma.inventory, it)
		end
	end
	for _, town in ipairs(Game.getTowns()) do
		local dp = player:getDepotChest(town:getId(), false)
		if dp then
			for _, it in ipairs(dp:getItems() or {}) do
				somar(soma.depot, it)
			end
		end
	end
	local d = {}
	for k, lista in pairs(soma) do
		d[k] = {}
		for id, n in pairs(lista) do
			if id > 0 then
				d[k][#d[k] + 1] = {id, n}
			end
		end
	end
	return d
end

-- Appearances: roupas (do outfits.xml) e montarias que o personagem tem
local roupasXml = nil
local function roupas()
	if roupasXml then
		return roupasXml
	end
	roupasXml = {[0] = {}, [1] = {}}
	local f = io.open("data/XML/outfits.xml", "r")
	if f then
		for linha in f:lines() do
			local tipo, look, nome = linha:match('<outfit type="(%d)" looktype="(%d+)" name="([^"]+)"')
			if tipo and not linha:find('enabled="no"') then
				table.insert(roupasXml[tonumber(tipo)], {tonumber(look), nome})
			end
		end
		f:close()
	end
	return roupasXml
end

local function cyAparencias(player)
	local o = player:getOutfit()
	local d = {cor = {o.lookHead, o.lookBody, o.lookLegs, o.lookFeet}, roupas = {}, montarias = {}}
	for _, r in ipairs(roupas()[player:getSex()] or {}) do
		if player:hasOutfit(r[1]) then
			local addons = (player:hasOutfit(r[1], 1) and 1 or 0) + (player:hasOutfit(r[1], 2) and 2 or 0)
			d.roupas[#d.roupas + 1] = {r[1], r[2], addons}
		end
	end
	for _, m in ipairs(Game.getMounts()) do
		if player:hasMount(m.id) then
			d.montarias[#d.montarias + 1] = {m.clientId, m.name}
		end
	end
	return d
end

-- Houses: as casas de uma cidade (ou as do jogador), com dono, aluguel e o leilao do site
local function cyCasas(player, cidade)
	cidade = (cidade or ""):lower()
	local d = {}
	local donos, lances = {}, {}
	local tamanhos = {}
	local r = um("SELECT h.`id`, h.`bid`, h.`bid_end`, h.`size`, h.`beds`, p.`name` AS dono, b.`name` AS lance FROM `houses` h LEFT JOIN `players` p ON p.`id` = h.`owner` LEFT JOIN `players` b ON b.`id` = h.`highest_bidder`")
	if r then
		repeat
			local id = result.getNumber(r, "id")
			donos[id] = result.getString(r, "dono")
			lances[id] = {result.getNumber(r, "bid"), result.getNumber(r, "bid_end"), result.getString(r, "lance")}
			tamanhos[id] = {result.getNumber(r, "size"), result.getNumber(r, "beds")}
		until not result.next(r)
		result.free(r)
	end
	for _, h in ipairs(Game.getHouses()) do
		local town = h:getTown()
		local nomeCidade = town and town:getName() or ""
		local minha = h:getOwnerGuid() == player:getGuid()
		if (cidade == "" and minha) or (cidade ~= "" and nomeCidade:lower() == cidade) then
			local l = lances[h:getId()] or {0, 0, ""}
			local t = tamanhos[h:getId()] or {0, 0}
			-- compacto (cabe numa mensagem): id, nome, aluguel, sqm, camas, dono, pago ate, lance, fim do leilao, quem deu o lance
			d[#d + 1] = {h:getId(), h:getName(), h:getRent(), math.max(t[1], h:getTileCount()), math.max(t[2], h:getBedCount()),
				donos[h:getId()] or "", h:getPaidUntil(), l[1], l[2], l[3] or ""}
		end
	end
	table.sort(d, function(a, b) return a[2] < b[2] end)
	while #d > 150 do
		table.remove(d)
	end
	return d
end

-- Combat Stats: ataque e elemento da arma, defesa, armadura, protecoes por elemento, bencaos, critico e leech
-- indice do absorbPercent do TFS (1 a 12) -> indice do elemento no cliente (Cyclopedia.clientCombat)
local ABSORB_CLIENTE = {[1] = 0, [2] = 3, [3] = 2, [4] = 1, [6] = 9, [7] = 10, [8] = 7, [9] = 8, [10] = 4, [11] = 5, [12] = 6}
local ELEMENTO_CLIENTE = {[COMBAT_PHYSICALDAMAGE] = 0, [COMBAT_FIREDAMAGE] = 1, [COMBAT_EARTHDAMAGE] = 2, [COMBAT_ENERGYDAMAGE] = 3,
	[COMBAT_ICEDAMAGE] = 4, [COMBAT_HOLYDAMAGE] = 5, [COMBAT_DEATHDAMAGE] = 6}
local function cyCombate(player)
	local d = {ataque = 0, elemento = 0, danoElemento = 0, tipoElemento = 0, defesa = 0, armadura = 0, bencaos = 0, protecoes = {}}
	local absorve = {}
	for slot = 1, 10 do
		local it = player:getSlotItem(slot)
		if it then
			local t = ItemType(it:getId())
			d.armadura = d.armadura + t:getArmor()
			if slot == CONST_SLOT_LEFT or slot == CONST_SLOT_RIGHT then
				d.defesa = math.max(d.defesa, t:getDefense() + t:getExtraDefense())
				if t:getAttack() > d.ataque then
					d.ataque = t:getAttack()
					local el = t:getElementType()
					if el and el ~= COMBAT_NONE and t:getElementDamage() > 0 then
						d.tipoElemento = ELEMENTO_CLIENTE[el] or 0
						d.danoElemento = math.floor(t:getElementDamage() * 100 / math.max(1, t:getAttack() + t:getElementDamage()))
						d.ataque = t:getAttack() + t:getElementDamage()
					end
				end
			end
			-- a protecao so vale no slot certo (anel, amuleto e armadura no corpo); a mochila nao conta
			if slot ~= CONST_SLOT_BACKPACK then
				local ab = t:getAbilities()
				for i, v in pairs(ab and ab.absorbPercent or {}) do
					if v ~= 0 and ABSORB_CLIENTE[i] then
						absorve[ABSORB_CLIENTE[i]] = (absorve[ABSORB_CLIENTE[i]] or 0) + v
					end
				end
			end
		end
	end
	for el, v in pairs(absorve) do
		d.protecoes[#d.protecoes + 1] = {el, v}
	end
	table.sort(d.protecoes, function(a, b) return a[1] < b[1] end)
	for b = 1, 6 do -- este servidor tem 6 bencaos (hasBlessing(7) em diante da erro)
		if player:hasBlessing(b) then
			d.bencaos = d.bencaos + 1
		end
	end
	d.critico = player:getSpecialSkill(SPECIALSKILL_CRITICALHITCHANCE)
	d.danoCritico = player:getSpecialSkill(SPECIALSKILL_CRITICALHITAMOUNT)
	d.vida = player:getSpecialSkill(SPECIALSKILL_LIFELEECHAMOUNT)
	d.mana = player:getSpecialSkill(SPECIALSKILL_MANALEECHAMOUNT)
	return d
end

-- Store Summary: XP Boost restante, bencaos, espacos de prey, coringas, hirelings e as ultimas compras da Store
local NOMES_BENCAO = {"Wisdom of Solitude", "Spark of the Phoenix", "Fire of the Suns", "Spiritual Shielding", "Embrace of Tibia", "Twist of Fate"}
local function cyStore(player)
	local d = {xp = math.max(0, player:getStorageValue(47060) - os.time()), bencaos = {}, compras = {},
		coringas = math.max(0, player:getStorageValue(48300)),
		preyPermanente = player:getStorageValue(48310) == 1 and 1 or 0,
		hirelings = numero("SELECT COUNT(*) AS `n` FROM `folgaot_hirelings` WHERE `player_id` = " .. player:getGuid())}
	for b = 1, 6 do
		if player:hasBlessing(b) then
			d.bencaos[#d.bencaos + 1] = {NOMES_BENCAO[b], 1}
		end
	end
	local r = um("SELECT `titulo`, `preco` FROM `folgaot_store_historico` WHERE `player_id` = " .. player:getGuid() .. " AND `preco` < 0 ORDER BY `data` DESC LIMIT 25")
	if r then
		repeat
			d.compras[#d.compras + 1] = {result.getString(r, "titulo"), -result.getNumber(r, "preco")}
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
	elseif acao == "cy_char" then
		local t = type(p.data) == "table" and p.data.t or ""
		if t == "geral" then
			enviar(player, "cy_geral", cyGeral(player))
		elseif t == "mortes" then
			enviar(player, "cy_mortes", cyMortes(player))
		elseif t == "kills" then
			enviar(player, "cy_kills", cyKills(player))
		elseif t == "itens" then
			enviar(player, "cy_itens", cyItens(player))
		elseif t == "aparencias" then
			enviar(player, "cy_aparencias", cyAparencias(player))
		elseif t == "casas" then
			enviar(player, "cy_casas", {cidade = p.data.cidade or "", casas = cyCasas(player, p.data.cidade)})
		elseif t == "combate" then
			enviar(player, "cy_combate", cyCombate(player))
		elseif t == "store" then
			enviar(player, "cy_store", cyStore(player))
		elseif t == "badges" then
			local vip = helblazerEhVip and helblazerEhVip(player) or false
			enviar(player, "cy_badges", {vip = vip, titulo = vip and "VIP do FolgaOt" or ""})
		end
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
