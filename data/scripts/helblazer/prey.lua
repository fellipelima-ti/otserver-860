--[[
	FolgaOt - Prey (como no Tibia atual)

	3 espacos de prey (o 3o so com VIP). Cada espaco sorteia 9 monstros (que nascem no mapa e combinam com o seu level);
	ao escolher um, ele recebe um bonus sorteado contra esse monstro por 2 horas:
	  Dano (+%), Defesa (-% de dano recebido dele), Experiencia (+%) ou Loot (% de chance de loot dobrado),
	  com 1 a 10 estrelas (8% a 40%).
	  - Lista nova: gratis a cada 20 horas; antes disso custa gold (level x 150).
	  - Coringas de prey (comprados na Store): 1 coringa troca o bonus (mantem o monstro; as estrelas nunca diminuem);
	    5 coringas escolhem qualquer monstro.
	  - Ao acabar as 2 horas (como no Tibia atual), cada espaco pode:
	      troca automatica de bonus: gasta 1 coringa, sorteia outro bonus (estrelas nunca diminuem) e renova 2 horas;
	      prey travado: gasta 5 coringas e renova 2 horas com o mesmo monstro e o mesmo bonus.
	No OTClient FolgaOt: janela do Prey (mod cliente/mods/folgaot_prey, opcode 206, botao no painel).
	Comandos: !prey, !prey escolher <espaco> <numero>, !prey lista <espaco>, !prey bonus <espaco>, !prey monstro <espaco> <nome>,
	!prey auto <espaco> <nada|bonus|travar>.
	Dados: tabela folgaot_prey; coringas no storage 48300.
]]

PREY = {opcode = 206, storageCoringas = 48300, storageSlotPermanente = 48310, duracao = 2 * 60 * 60, listaGratis = 20 * 60 * 60, goldPorLevel = 150}
local P = PREY
local BONUS = {"dano", "defesa", "xp", "loot"}
local NOME_BONUS = {dano = "Dano", defesa = "Defesa", xp = "Experiencia", loot = "Loot"}

local function valor(estrelas)
	return math.floor(4.5 + estrelas * 3.55) -- 1 estrela = 8%, 10 estrelas = 40%
end

-- ------------------------------------------------------------------ monstros que podem ser prey (nascem no mapa)
local candidatos = {}
local function montarCandidatos()
	local nascem = {}
	local f = io.open("data/world/forgotten-spawn.xml", "r")
	if f then
		for nome in f:read("*a"):gmatch('<monster name="([^"]+)"') do
			nascem[nome:lower()] = true
		end
		f:close()
	end
	candidatos = {}
	for nome in pairs(nascem) do
		local mt = MonsterType(nome)
		if mt and not mt:isBoss() and mt:experience() > 0 and mt:name() ~= "Saco de Pancada" and (mt:outfit().lookType or 0) > 0 then
			candidatos[#candidatos + 1] = {nome = mt:name(), exp = mt:experience()}
		end
	end
	table.sort(candidatos, function(a, b) return a.exp < b.exp end)
end

local function sortearLista(level, sem)
	local faixa = {}
	local lo, hi = math.max(5, level / 2), math.max(60, level * 25)
	for _, c in ipairs(candidatos) do
		if c.exp >= lo and c.exp <= hi and not sem[c.nome:lower()] then
			faixa[#faixa + 1] = c.nome
		end
	end
	if #faixa < 9 then
		faixa = {}
		for _, c in ipairs(candidatos) do
			if not sem[c.nome:lower()] then
				faixa[#faixa + 1] = c.nome
			end
		end
	end
	local escolhidos, lista = {}, {}
	while #lista < 9 and #lista < #faixa do
		local n = faixa[math.random(#faixa)]
		if not escolhidos[n] then
			escolhidos[n] = true
			lista[#lista + 1] = n
		end
	end
	return lista
end

-- ------------------------------------------------------------------ dados por jogador
local dados = {} -- [guid] = {[slot] = {monstro, bonus, estrelas, fim, opcoes = {..}, gratis}}
local porMonstro = {} -- [guid] = {[monstro minusculo] = slot}

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_prey` (
		`player_id` int NOT NULL, `slot` tinyint NOT NULL,
		`monstro` varchar(64) NOT NULL DEFAULT '', `bonus` varchar(10) NOT NULL DEFAULT '',
		`estrelas` tinyint NOT NULL DEFAULT 0, `fim` bigint NOT NULL DEFAULT 0,
		`opcoes` varchar(1024) NOT NULL DEFAULT '', `gratis` bigint NOT NULL DEFAULT 0,
		PRIMARY KEY (`player_id`, `slot`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
	local r = db.storeQuery("SHOW COLUMNS FROM `folgaot_prey` LIKE 'auto'")
	if r then
		result.free(r)
	else
		db.query("ALTER TABLE `folgaot_prey` ADD COLUMN `auto` tinyint NOT NULL DEFAULT 0")
	end
end

local function reindexar(guid)
	porMonstro[guid] = {}
	for slot, s in pairs(dados[guid] or {}) do
		if s.monstro ~= "" and s.fim > os.time() then
			porMonstro[guid][s.monstro:lower()] = slot
		end
	end
end

local function gravar(guid, slot)
	local s = dados[guid][slot]
	db.asyncQuery(string.format("INSERT INTO `folgaot_prey` (`player_id`, `slot`, `monstro`, `bonus`, `estrelas`, `fim`, `opcoes`, `gratis`, `auto`) VALUES (%d, %d, %s, %s, %d, %d, %s, %d, %d) ON DUPLICATE KEY UPDATE `monstro` = VALUES(`monstro`), `bonus` = VALUES(`bonus`), `estrelas` = VALUES(`estrelas`), `fim` = VALUES(`fim`), `opcoes` = VALUES(`opcoes`), `gratis` = VALUES(`gratis`), `auto` = VALUES(`auto`)",
		guid, slot, db.escapeString(s.monstro), db.escapeString(s.bonus), s.estrelas, s.fim, db.escapeString(table.concat(s.opcoes, ";")), s.gratis, s.auto or 0))
end

local function slotLiberado(player, slot)
	return slot <= 2 or player:getGroup():getAccess() or (helblazerEhVip and helblazerEhVip(player))
		or player:getStorageValue(PREY.storageSlotPermanente) == 1 -- comprado na Store antes de sair de la (continua valendo)
end

local function emUso(guid)
	local sem = {}
	for _, s in pairs(dados[guid] or {}) do
		if s.monstro ~= "" then
			sem[s.monstro:lower()] = true
		end
	end
	return sem
end

local function carregar(player)
	local guid = player:getGuid()
	dados[guid] = {}
	for slot = 1, 3 do
		dados[guid][slot] = {monstro = "", bonus = "", estrelas = 0, fim = 0, opcoes = {}, gratis = 0, auto = 0}
	end
	local r = db.storeQuery("SELECT * FROM `folgaot_prey` WHERE `player_id` = " .. guid)
	if r then
		repeat
			local slot = result.getNumber(r, "slot")
			if dados[guid][slot] then
				local s = dados[guid][slot]
				s.monstro, s.bonus = result.getString(r, "monstro"), result.getString(r, "bonus")
				s.estrelas, s.fim, s.gratis = result.getNumber(r, "estrelas"), result.getNumber(r, "fim"), result.getNumber(r, "gratis")
				s.auto = result.getNumber(r, "auto") or 0
				s.opcoes = {}
				for n in result.getString(r, "opcoes"):gmatch("[^;]+") do
					s.opcoes[#s.opcoes + 1] = n
				end
			end
		until not result.next(r)
		result.free(r)
	end
	for slot = 1, 3 do
		local s = dados[guid][slot]
		if s.monstro ~= "" and s.fim <= os.time() then
			folgaotPreyAcabou(player, slot, true)
		end
		if s.monstro == "" and #s.opcoes == 0 then
			s.opcoes = sortearLista(player:getLevel(), emUso(guid))
			gravar(guid, slot)
		end
	end
	reindexar(guid)
end

local function coringas(player)
	return math.max(0, player:getStorageValue(P.storageCoringas))
end

function folgaotDarCoringas(player, n)
	player:setStorageValue(P.storageCoringas, coringas(player) + n)
end

-- ------------------------------------------------------------------ acoes
-- manter: troca de bonus com coringa (como no Tibia atual, as estrelas nunca diminuem)
local function sortearBonus(s, manter)
	local minimo = manter and math.max(1, s.estrelas or 1) or 1
	s.bonus = BONUS[math.random(#BONUS)]
	s.estrelas = math.random(minimo, 10)
end

local NOME_AUTO = {[0] = "nada", [1] = "troca automatica de bonus (1 coringa)", [2] = "prey travado (5 coringas)"}

-- o prey de um espaco acabou: troca automatica, prey travado ou fim (lista nova)
function folgaotPreyAcabou(player, slot, silencioso)
	local guid = player:getGuid()
	local s = dados[guid] and dados[guid][slot]
	if not s or s.monstro == "" then
		return
	end
	local custo = (s.auto == 2 and 5) or (s.auto == 1 and 1) or 0
	if custo > 0 and coringas(player) >= custo then
		folgaotDarCoringas(player, -custo)
		if s.auto == 1 then
			sortearBonus(s, true)
		end
		s.fim = os.time() + P.duracao
		gravar(guid, slot)
		reindexar(guid)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Prey] Espaco %d renovado (%s): %s com %s +%d%% (%d estrelas) por mais 2 horas. %d coringa(s) usado(s).",
			slot, s.auto == 2 and "prey travado" or "troca automatica", s.monstro, NOME_BONUS[s.bonus], valor(s.estrelas), s.estrelas, custo))
		return
	end
	if custo > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Prey] Faltaram coringas para renovar o espaco %d automaticamente (precisa de %d).", slot, custo))
	end
	s.monstro, s.bonus, s.estrelas = "", "", 0
	s.opcoes = sortearLista(player:getLevel(), emUso(guid))
	gravar(guid, slot)
	reindexar(guid)
	if not silencioso or custo > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prey] O prey do espaco " .. slot .. " acabou. Escolha outro: !prey")
	end
end

local function definirAuto(player, slot, modo)
	local guid = player:getGuid()
	slot = tonumber(slot)
	local s = slot and dados[guid][slot]
	if not s then
		return false, "Espaco invalido (1, 2 ou 3)."
	end
	if not slotLiberado(player, slot) then
		return false, "O 3o espaco de prey e so para VIP (!vip)."
	end
	local m = ({nada = 0, ["0"] = 0, bonus = 1, ["1"] = 1, travar = 2, travado = 2, ["2"] = 2})[tostring(modo or ""):lower()]
	if not m then
		return false, "Use: !prey auto <espaco> nada | bonus | travar"
	end
	s.auto = m
	gravar(guid, slot)
	return true, "Espaco " .. slot .. " ao acabar: " .. NOME_AUTO[m] .. "."
end

local function escolher(player, slot, n)
	local guid = player:getGuid()
	slot, n = tonumber(slot), tonumber(n)
	local s = slot and dados[guid][slot]
	if not s then
		return false, "Espaco invalido (1, 2 ou 3)."
	end
	if not slotLiberado(player, slot) then
		return false, "O 3o espaco de prey e so para VIP (!vip)."
	end
	if s.monstro ~= "" and s.fim > os.time() then
		return false, "Esse espaco ja tem um prey ativo."
	end
	local nome = n and s.opcoes[n]
	if not nome then
		return false, "Escolha um monstro da lista (1 a " .. #s.opcoes .. ")."
	end
	s.monstro, s.fim, s.opcoes = nome, os.time() + P.duracao, {}
	sortearBonus(s)
	gravar(guid, slot)
	reindexar(guid)
	return true, string.format("Prey %d: %s com %s +%d%% (%d estrelas) por 2 horas.", slot, nome, NOME_BONUS[s.bonus], valor(s.estrelas), s.estrelas)
end

local function novaLista(player, slot)
	local guid = player:getGuid()
	slot = tonumber(slot)
	local s = slot and dados[guid][slot]
	if not s then
		return false, "Espaco invalido."
	end
	if not slotLiberado(player, slot) then
		return false, "O 3o espaco de prey e so para VIP (!vip)."
	end
	local custo = 0
	if s.gratis > os.time() then
		custo = player:getLevel() * P.goldPorLevel
		if player:getMoney() + player:getBankBalance() < custo then
			return false, string.format("Lista nova custa %d gold (gratis em %d min).", custo, math.ceil((s.gratis - os.time()) / 60))
		end
		player:removeTotalMoney(custo)
	else
		s.gratis = os.time() + P.listaGratis
	end
	s.monstro, s.bonus, s.estrelas, s.fim = "", "", 0, 0
	s.opcoes = sortearLista(player:getLevel(), emUso(guid))
	gravar(guid, slot)
	reindexar(guid)
	return true, "Lista nova no espaco " .. slot .. (custo > 0 and (" (" .. custo .. " gold).") or " (gratis).")
end

local function trocarBonus(player, slot)
	local guid = player:getGuid()
	slot = tonumber(slot)
	local s = slot and dados[guid][slot]
	if not s or s.monstro == "" or s.fim <= os.time() then
		return false, "Esse espaco nao tem prey ativo."
	end
	if coringas(player) < 1 then
		return false, "Voce precisa de 1 coringa de prey (compre na Store)."
	end
	folgaotDarCoringas(player, -1)
	sortearBonus(s, true)
	s.fim = os.time() + P.duracao
	gravar(guid, slot)
	return true, string.format("Novo bonus: %s +%d%% (%d estrelas), mais 2 horas.", NOME_BONUS[s.bonus], valor(s.estrelas), s.estrelas)
end

-- racas do Tibia (FOLGAOT_RACAS) para a janela de Prey oficial do cliente: lista completa e escolha por raceId
local nomePorRaca = nil
local function nomeDaRaca(id)
	if not nomePorRaca then
		nomePorRaca = {}
		for nome, r in pairs(FOLGAOT_RACAS or {}) do
			nomePorRaca[r.r] = nome
		end
	end
	return nomePorRaca[tonumber(id) or 0]
end

local function racasEscolhiveis()
	local l = {}
	for _, c in ipairs(candidatos) do
		local r = FOLGAOT_RACAS and FOLGAOT_RACAS[c.nome:lower()]
		if r then
			l[#l + 1] = r.r
		end
	end
	return l
end

local function escolherQualquer(player, slot, nome)
	local guid = player:getGuid()
	slot = tonumber(slot)
	local s = slot and dados[guid][slot]
	if not s then
		return false, "Espaco invalido."
	end
	if not slotLiberado(player, slot) then
		return false, "O 3o espaco de prey e so para VIP (!vip)."
	end
	local mt = MonsterType(nome or "")
	if not mt or mt:isBoss() or mt:experience() <= 0 then
		return false, "Monstro invalido."
	end
	if emUso(guid)[mt:name():lower()] and s.monstro:lower() ~= mt:name():lower() then
		return false, mt:name() .. " ja esta em outro espaco."
	end
	if coringas(player) < 5 then
		return false, "Voce precisa de 5 coringas de prey (compre na Store)."
	end
	folgaotDarCoringas(player, -5)
	s.monstro, s.fim, s.opcoes = mt:name(), os.time() + P.duracao, {}
	sortearBonus(s)
	gravar(guid, slot)
	reindexar(guid)
	return true, string.format("Prey %d: %s com %s +%d%% (%d estrelas) por 2 horas.", slot, mt:name(), NOME_BONUS[s.bonus], valor(s.estrelas), s.estrelas)
end

-- ------------------------------------------------------------------ efeitos
local function preyDe(player, monstro)
	local pm = porMonstro[player:getGuid()]
	local slot = pm and pm[monstro:getName():lower()]
	if not slot then
		return nil
	end
	local s = dados[player:getGuid()][slot]
	if s.fim <= os.time() then
		folgaotPreyAcabou(player, slot)
		if s.monstro == "" or s.fim <= os.time() then
			return nil
		end
	end
	return s.bonus, valor(s.estrelas) / 100
end

local ataque = CreatureEvent("FolgaOtPreyMonstro")
function ataque.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if attacker and attacker:isPlayer() and primaryType ~= COMBAT_HEALING and primaryDamage + secondaryDamage > 0 then
		local b, v = preyDe(attacker, creature)
		if b == "dano" then
			primaryDamage = math.floor(primaryDamage * (1 + v))
			secondaryDamage = math.floor(secondaryDamage * (1 + v))
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
ataque:register()

local defesa = CreatureEvent("FolgaOtPreyJogador")
function defesa.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if attacker and attacker:isMonster() and primaryType ~= COMBAT_HEALING and primaryDamage + secondaryDamage > 0 then
		local b, v = preyDe(creature, attacker)
		if b == "defesa" then
			primaryDamage = math.floor(primaryDamage * (1 - v))
			secondaryDamage = math.floor(secondaryDamage * (1 - v))
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
defesa:register()

local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	if source and source:isMonster() then
		local b, v = preyDe(player, source)
		if b == "xp" then
			return experiencia * (1 + v)
		end
	end
	return experiencia
end
xp:register()

local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	local player = Player(corpse:getCorpseOwner())
	if not player or configManager.getNumber(configKeys.RATE_LOOT) == 0 or player:getStamina() <= 840 then
		return
	end
	local b, v = preyDe(player, monster)
	if b == "loot" and math.random(100) <= v * 100 then
		for _, lootItem in ipairs(monster:getType():getLoot()) do
			corpse:createLootItem(lootItem)
		end
	end
end
loot:register(-1)

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtPreyMonstro")
	return true
end
nascer:register()

-- ------------------------------------------------------------------ janela e comandos
local function estado(player)
	local guid = player:getGuid()
	local slots = {}
	for slot = 1, 3 do
		local s = dados[guid][slot]
		local ativo = s.monstro ~= "" and s.fim > os.time()
		local look = nil
		if ativo then
			local o = MonsterType(s.monstro):outfit()
			look = {o.lookType or 0, o.lookHead or 0, o.lookBody or 0, o.lookLegs or 0, o.lookFeet or 0, o.lookAddons or 0}
		end
		slots[slot] = {
			liberado = slotLiberado(player, slot), ativo = ativo, monstro = s.monstro, bonus = s.bonus,
			nomeBonus = NOME_BONUS[s.bonus] or "", estrelas = s.estrelas, valor = ativo and valor(s.estrelas) or 0,
			resta = ativo and (s.fim - os.time()) or 0, opcoes = ativo and {} or s.opcoes,
			gratisEm = math.max(0, s.gratis - os.time()), custoLista = player:getLevel() * P.goldPorLevel, look = look,
			looks = {}, auto = s.auto or 0,
		}
		if not ativo then
			for i, nome in ipairs(s.opcoes) do
				local mt = MonsterType(nome)
				local o = mt and mt:outfit() or {}
				slots[slot].looks[i] = {o.lookType or 0, o.lookHead or 0, o.lookBody or 0, o.lookLegs or 0, o.lookFeet or 0, o.lookAddons or 0}
			end
		end
	end
	return {slots = slots, coringas = coringas(player), gold = player:getMoney() + player:getBankBalance(),
		mao = player:getMoney(), banco = player:getBankBalance(),
		duracao = P.duracao, listaGratis = P.listaGratis}
end

local comJanela = {}
local function enviar(player, acao, d)
	player:sendExtendedOpcode(P.opcode, json.encode({action = acao, data = d or {}}))
end

local function responder(player, ok, msg)
	if comJanela[player:getId()] then
		enviar(player, "msg", {texto = msg, erro = not ok})
		enviar(player, "estado", estado(player))
	end
	if ok then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Prey] " .. msg)
	else
		player:sendCancelMessage(msg)
	end
end

local evento = CreatureEvent("FolgaOtPreyOpcode")
function evento.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= P.opcode then
		return true
	end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then
		return true
	end
	local d = type(p.data) == "table" and p.data or {}
	if p.action == "ola" then
		comJanela[player:getId()] = true
	elseif p.action == "estado" then
		enviar(player, "estado", estado(player))
	elseif p.action == "escolher" then
		responder(player, escolher(player, d.slot, d.n))
	elseif p.action == "lista" then
		responder(player, novaLista(player, d.slot))
	elseif p.action == "bonus" then
		responder(player, trocarBonus(player, d.slot))
	elseif p.action == "monstro" then
		responder(player, escolherQualquer(player, d.slot, d.nome or nomeDaRaca(d.raceId)))
	elseif p.action == "todos" then
		-- janela oficial: lista de todos os monstros (escolher um custa 5 coringas)
		local s = dados[player:getGuid()][tonumber(d.slot) or 0]
		if s then
			enviar(player, "todos", {slot = tonumber(d.slot), racas = racasEscolhiveis(), gratisEm = math.max(0, s.gratis - os.time()),
				coringas = coringas(player), auto = s.auto or 0})
		end
	elseif p.action == "auto" then
		responder(player, definirAuto(player, d.slot, d.modo))
	end
	return true
end
evento:register()

local login = CreatureEvent("FolgaOtPreyLogin")
function login.onLogin(player)
	carregar(player)
	player:registerEvent("FolgaOtPreyOpcode")
	player:registerEvent("FolgaOtPreyJogador")
	player:registerEvent("FolgaOtPreyLogout")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtPreyLogout")
function logout.onLogout(player)
	local guid = player:getGuid()
	dados[guid], porMonstro[guid] = nil, nil
	comJanela[player:getId()] = nil
	return true
end
logout:register()

-- a cada minuto: prey que acabou (troca automatica, prey travado ou fim)
local vigiar = GlobalEvent("FolgaOtPreyVigiar")
function vigiar.onThink(interval)
	local agora = os.time()
	for _, player in ipairs(Game.getPlayers()) do
		local d = dados[player:getGuid()]
		if d then
			for slot = 1, 3 do
				if d[slot].monstro ~= "" and d[slot].fim <= agora then
					folgaotPreyAcabou(player, slot)
				end
			end
		end
	end
	return true
end
vigiar:interval(60000)
vigiar:register()

local iniciar = GlobalEvent("FolgaOtPreyIniciar")
function iniciar.onStartup()
	instalar()
	montarCandidatos()
	print(string.format(">> [Prey] %d monstros podem ser prey", #candidatos))
	return true
end
iniciar:register()

local cmd = TalkAction("!prey")
function cmd.onSay(player, words, param)
	local a, b, c = param:match("^%s*(%S*)%s*(%S*)%s*(.-)%s*$")
	a = (a or ""):lower()
	if a == "escolher" then
		responder(player, escolher(player, b, c))
	elseif a == "lista" then
		responder(player, novaLista(player, b))
	elseif a == "bonus" then
		responder(player, trocarBonus(player, b))
	elseif a == "monstro" then
		responder(player, escolherQualquer(player, b, c))
	elseif a == "auto" then
		responder(player, definirAuto(player, b, c))
	else
		local e = estado(player)
		local linhas = {}
		for slot, s in ipairs(e.slots) do
			if not s.liberado then
				linhas[#linhas + 1] = slot .. ") so para VIP"
			elseif s.ativo then
				linhas[#linhas + 1] = string.format("%d) %s - %s +%d%% (%d estrelas), resta %d min. Ao acabar: %s", slot, s.monstro, s.nomeBonus, s.valor, s.estrelas, math.ceil(s.resta / 60), NOME_AUTO[s.auto] or "nada")
			else
				local o = {}
				for i, n in ipairs(s.opcoes) do
					o[#o + 1] = i .. "." .. n
				end
				linhas[#linhas + 1] = string.format("%d) escolha: %s", slot, table.concat(o, ", "))
			end
		end
		player:showTextDialog(10561, "Prey (" .. e.coringas .. " coringas)\n\n" .. table.concat(linhas, "\n\n") ..
			"\n\n!prey escolher <espaco> <numero>\n!prey lista <espaco> (nova lista)\n!prey bonus <espaco> (1 coringa)\n!prey monstro <espaco> <nome> (5 coringas)\n!prey auto <espaco> nada|bonus|travar (ao acabar)")
	end
	return false
end
cmd:separator(" ")
cmd:register()
