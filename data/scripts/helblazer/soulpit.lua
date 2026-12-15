--[[
	FolgaOt - Soul Pit (Tibia 2025), feita aqui com as regras do Canary (data-otservbr-global/lib/others/soulpit.lua)
	  - Soul cores caem dos monstros (SOULPIT.chanceCore): 15% de ser do proprio monstro, senao de outro monstro da mesma
	    classe do bestiario. Soul prism cai mais raro. Usar um soul core em outro funde os dois num soul core aleatorio.
	  - Use um soul core no obelisco (32375, 31157, 8) com o grupo (ate 5) nos pisos ao lado: o grupo vai para a arena e
	    enfrenta 4 ondas do monstro do core, com copias "empilhadas" (x1, x5, x15 e o chefe x40 com uma habilidade sorteada:
	    critico forte ou dano reduzido conforme perde vida). Pilhas tem vida x pilha e dano maior. 10 minutos de limite.
	  - Vencendo, todos ganham a Animus Mastery do monstro: +1% de experiencia contra ele (mais 0,1% a cada 10 masteries,
	    ate 4%). !animus mostra as suas.
	Entrada: !tp soulpit (ou a escada do mapa). Dados: tabela folgaot_animus.
]]

SOULPIT = {
	chanceCore = 50,          -- em 10000 por monstro morto (0,5%)
	chanceMesmoMonstro = 15,  -- %
	chancePrisma = 10,        -- em 10000 (0,1%)
	nivel = 8,
	obeliscoInativo = 17367, obeliscoAtivo = 17379,
	obelisco = Position(32375, 31157, 8),
	chefe = Position(32376, 31144, 8),
	saida = Position(32373, 31158, 8),
	area = {de = Position(32362, 31132, 8), ate = Position(32390, 31153, 8)},
	lugares = {
		{Position(32375, 31158, 8), Position(32373, 31151, 8)},
		{Position(32375, 31159, 8), Position(32374, 31151, 8)},
		{Position(32375, 31160, 8), Position(32375, 31151, 8)},
		{Position(32375, 31161, 8), Position(32376, 31151, 8)},
		{Position(32375, 31162, 8), Position(32377, 31151, 8)},
	},
	ondas = {{[1] = 7}, {[1] = 4, [5] = 3}, {[1] = 5, [15] = 2}, {[1] = 3, [5] = 3, [40] = 1}},
	efeitos = {[1] = CONST_ME_TELEPORT, [5] = CONST_ME_ORANGETELEPORT, [15] = CONST_ME_REDTELEPORT, [40] = CONST_ME_PURPLETELEPORT},
	tempoLimite = 10 * 60,
	variacoes = {["horse soul core (taupe)"] = "Horse", ["horse soul core (brown)"] = "Brown Horse", ["horse soul core (gray)"] = "Grey Horse",
		["nomad soul core (basic)"] = "Nomad", ["nomad soul core (blue)"] = "Nomad Blue", ["nomad soul core (female)"] = "Nomad Female",
		["butterfly soul core (purple)"] = "Purple Butterfly", ["butterfly soul core (blue)"] = "Blue Butterfly", ["butterfly soul core (red)"] = "Red Butterfly"},
}
local S = SOULPIT

db.query([[CREATE TABLE IF NOT EXISTS `folgaot_animus` (
	`player_id` int NOT NULL, `monstro` varchar(64) NOT NULL,
	PRIMARY KEY (`player_id`, `monstro`),
	FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])

-- ------------------------------------------------------------------ soul cores do servidor
local cores, corPorMonstro, coresPorClasse = {}, {}, {}
local function monstroDoCore(nome)
	nome = nome:lower()
	if S.variacoes[nome] then
		return S.variacoes[nome]
	end
	return nome:match("^(.-) soul core$")
end

local function carregarCores()
	for id = 17000, 23000 do
		local it = ItemType(id)
		local nome = it and it:getId() ~= 0 and it:getName() or ""
		if nome:find(" soul core") then
			local m = monstroDoCore(nome)
			local mt = m and MonsterType(m)
			if mt then
				cores[#cores + 1] = id
				corPorMonstro[mt:name():lower()] = id
				local raca = FOLGAOT_RACAS and FOLGAOT_RACAS[mt:name():lower()]
				if raca then
					coresPorClasse[raca.c] = coresPorClasse[raca.c] or {}
					table.insert(coresPorClasse[raca.c], id)
				end
			end
		end
	end
end

local inicio = GlobalEvent("FolgaOtSoulPitInicio")
function inicio.onStartup()
	carregarCores()
	print(string.format(">> [Soul Pit] %d soul cores de monstros que existem aqui", #cores))
	-- obelisco no lugar (o mapa do Canary tem; o nosso mapa veio antes do item existir)
	local t = Tile(S.obelisco)
	if t and not t:getItemById(S.obeliscoInativo) and not t:getItemById(S.obeliscoAtivo) then
		Game.createItem(S.obeliscoInativo, 1, S.obelisco)
	end
	return true
end
inicio:register()

-- ------------------------------------------------------------------ Animus Mastery
local animus = {} -- guid -> {[monstro] = true, n = quantidade}
local function carregarAnimus(guid)
	if animus[guid] then
		return animus[guid]
	end
	local t = {n = 0}
	local r = db.storeQuery("SELECT `monstro` FROM `folgaot_animus` WHERE `player_id` = " .. guid)
	if r then
		repeat
			t[result.getString(r, "monstro")] = true
			t.n = t.n + 1
		until not result.next(r)
		result.free(r)
	end
	animus[guid] = t
	return t
end

function folgaotAnimusBonus(player)
	local n = carregarAnimus(player:getGuid()).n
	return math.min(4, 1 + math.floor(n / 10) * 0.1)
end

function folgaotDarAnimus(player, nome)
	nome = nome:lower()
	local t = carregarAnimus(player:getGuid())
	if t[nome] then
		return false
	end
	t[nome] = true
	t.n = t.n + 1
	db.asyncQuery(string.format("INSERT IGNORE INTO `folgaot_animus` (`player_id`, `monstro`) VALUES (%d, %s)", player:getGuid(), db.escapeString(nome)))
	return true
end

local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	if source and source:isMonster() and carregarAnimus(player:getGuid())[source:getName():lower()] then
		return experiencia * (1 + folgaotAnimusBonus(player) / 100)
	end
	return experiencia
end
xp:register()

local sair = CreatureEvent("FolgaOtAnimusLogout")
function sair.onLogout(player)
	animus[player:getGuid()] = nil
	return true
end
sair:register()

-- ------------------------------------------------------------------ queda de soul core e soul prism
local queda = EventCallback
queda.onDropLoot = function(monster, corpse)
	if #cores == 0 or monster:getMaster() or not corpse:isContainer() then
		return
	end
	local player = Player(corpse:getCorpseOwner())
	if not player or monster:getType():isBoss() then
		return
	end
	if math.random(10000) <= S.chanceCore then
		local nome = monster:getName():lower()
		local id
		if math.random(100) <= S.chanceMesmoMonstro then
			id = corPorMonstro[nome]
		end
		if not id then
			local raca = FOLGAOT_RACAS and FOLGAOT_RACAS[nome]
			local lista = raca and coresPorClasse[raca.c] or cores
			id = lista[math.random(#lista)]
		end
		corpse:addItem(id, 1)
	end
	if math.random(10000) <= S.chancePrisma then
		local prisma = ItemType("soul prism")
		if prisma and prisma:getId() ~= 0 then
			corpse:addItem(prisma:getId(), 1)
		end
	end
end
queda:register(-1)

-- ------------------------------------------------------------------ a luta
local luta = nil -- {monstro, jogadores = {cid...}, onda, vivos = {mid = true}, fim, checar}
local pilhas = {} -- monster id -> pilha
local habilidade = {} -- monster id -> "critico" | "furia"

local function emArena(pos)
	return pos.z == S.area.de.z and pos.x >= S.area.de.x and pos.x <= S.area.ate.x and pos.y >= S.area.de.y and pos.y <= S.area.ate.y
end

local function posicaoLivre()
	for _ = 1, 60 do
		local p = Position(math.random(S.area.de.x, S.area.ate.x), math.random(S.area.de.y, S.area.ate.y), S.area.de.z)
		local t = Tile(p)
		if t and t:getGround() and not t:hasProperty(CONST_PROP_BLOCKSOLID) and not t:getTopCreature() and not t:hasFlag(TILESTATE_PROTECTIONZONE) then
			return p
		end
	end
	return S.chefe
end

local function obelisco(ativo)
	local t = Tile(S.obelisco)
	if not t then
		return
	end
	local de, para = ativo and S.obeliscoInativo or S.obeliscoAtivo, ativo and S.obeliscoAtivo or S.obeliscoInativo
	local it = t:getItemById(de)
	if it then
		it:transform(para)
	end
end

local function jogadoresNaArena()
	local l = {}
	for _, p in ipairs(Game.getPlayers()) do
		if emArena(p:getPosition()) then
			l[#l + 1] = p
		end
	end
	return l
end

local function terminar(venceu)
	if not luta then
		return
	end
	for mid in pairs(luta.vivos) do
		local m = Monster(mid)
		if m then
			m:remove()
		end
		pilhas[mid], habilidade[mid] = nil, nil
	end
	for _, p in ipairs(jogadoresNaArena()) do
		if venceu then
			if folgaotDarAnimus(p, luta.monstro) then
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Soul Pit] Voce derrotou o nucleo da alma de %s e desbloqueou a Animus Mastery dele (+%.1f%% de experiencia contra ele). !animus",
					luta.nomeBonito, folgaotAnimusBonus(p)))
			else
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Soul Pit] Voce derrotou o nucleo da alma de " .. luta.nomeBonito .. " (a Animus Mastery dele voce ja tinha).")
			end
			if folgaotDarConquista then folgaotDarConquista(p, 521) end
		else
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Soul Pit] O tempo acabou.")
		end
		p:teleportTo(S.saida)
		p:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	end
	if luta.checar then
		stopEvent(luta.checar)
	end
	luta = nil
	obelisco(false)
end

local function criarPilha(nome, pos, pilha)
	local m = Game.createMonster(nome, pos, false, true)
	if not m then
		return nil
	end
	if pilha > 1 then
		m:setMaxHealth(m:getMaxHealth() * pilha)
		m:addHealth(m:getMaxHealth())
		m:setSkull(pilha >= 40 and SKULL_RED or (pilha >= 15 and SKULL_ORANGE or SKULL_YELLOW))
	end
	pilhas[m:getId()] = pilha
	m:registerEvent("FolgaOtSoulPitMonstro")
	if pilha >= 40 then
		habilidade[m:getId()] = math.random(2) == 1 and "critico" or "furia"
	end
	return m
end

local function proximaOnda()
	if not luta then
		return
	end
	luta.onda = luta.onda + 1
	local onda = S.ondas[luta.onda]
	if not onda then
		return terminar(true)
	end
	for _, p in ipairs(jogadoresNaArena()) do
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Soul Pit] Onda %d de %d!", luta.onda, #S.ondas))
	end
	for pilha, qtd in pairs(onda) do
		for _ = 1, qtd do
			local pos = pilha == 40 and S.chefe or posicaoLivre()
			pos:sendMagicEffect(S.efeitos[pilha] or CONST_ME_TELEPORT)
			local m = criarPilha(luta.monstro, pos, pilha)
			if m then
				luta.vivos[m:getId()] = true
			end
		end
	end
end

local function conferir()
	if not luta then
		return
	end
	luta.checar = nil
	if #jogadoresNaArena() == 0 then
		return terminar(false)
	end
	if os.time() >= luta.fim then
		return terminar(false)
	end
	local algum = false
	for mid in pairs(luta.vivos) do
		if Monster(mid) then
			algum = true
		else
			luta.vivos[mid] = nil
			pilhas[mid], habilidade[mid] = nil, nil
		end
	end
	if not algum then
		proximaOnda()
	end
	if luta then
		luta.checar = addEvent(conferir, 4500)
	end
end

-- dano: pilhas batem mais forte; o chefe x40 tem critico ou fica mais resistente com menos vida
local danoJogador = CreatureEvent("FolgaOtSoulPitJogador")
function danoJogador.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if attacker and attacker:isMonster() and pilhas[attacker:getId()] and primaryType ~= COMBAT_HEALING then
		local pilha = pilhas[attacker:getId()]
		local mult = 1 + (pilha - 1) * 0.1
		if habilidade[attacker:getId()] == "critico" and math.random(100) <= 50 then
			mult = mult * 1.25
			creature:getPosition():sendMagicEffect(CONST_ME_CRITICAL_DAMAGE)
		end
		primaryDamage = math.floor(primaryDamage * mult)
		secondaryDamage = math.floor(secondaryDamage * mult)
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
danoJogador:register()

local danoMonstro = CreatureEvent("FolgaOtSoulPitMonstro")
function danoMonstro.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if habilidade[creature:getId()] == "furia" and primaryType ~= COMBAT_HEALING then
		local vida = creature:getHealth() / math.max(1, creature:getMaxHealth())
		local mult = vida > 0.8 and 1 or (vida > 0.6 and 0.9 or (vida > 0.4 and 0.75 or (vida > 0.2 and 0.6 or 0.4)))
		primaryDamage = math.floor(primaryDamage * mult)
		secondaryDamage = math.floor(secondaryDamage * mult)
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
danoMonstro:register()

-- ------------------------------------------------------------------ usar soul core (no obelisco ou em outro core)
local usar = Action()
function usar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or type(target) ~= "userdata" or not target.isItem or not target:isItem() then
		return false
	end
	-- fundir dois soul cores
	if target:getId() ~= S.obeliscoInativo and target:getId() ~= S.obeliscoAtivo then
		if not target:getName():find(" soul core") or (item == target and item:getCount() <= 1) then
			return false
		end
		if #cores == 0 then
			return false
		end
		local novo = cores[math.random(#cores)]
		item:remove(1)
		target:remove(1)
		player:addItem(novo, 1)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Soul Pit] Voce fundiu os nucleos e recebeu um " .. ItemType(novo):getName() .. ".")
		return true
	end
	if target:getId() == S.obeliscoAtivo or luta then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Soul Pit] Alguem ja esta lutando na Soul Pit!")
		return true
	end
	local nomeMonstro = monstroDoCore(item:getName())
	local mt = nomeMonstro and MonsterType(nomeMonstro)
	if not mt then
		player:sendCancelMessage("Esse nucleo nao serve aqui.")
		return true
	end
	local grupo, noLugar = {}, false
	for _, l in ipairs(S.lugares) do
		local t = Tile(l[1])
		local c = t and t:getTopCreature()
		if c and c:isPlayer() then
			if c == player then
				noLugar = true
			end
			if c:getLevel() < S.nivel and c:getAccountType() < ACCOUNT_TYPE_GAMEMASTER then
				player:sendCancelMessage(string.format("Todos precisam ter level %d ou mais.", S.nivel))
				return true
			end
			grupo[#grupo + 1] = {c, l[2]}
		end
	end
	if not noLugar then
		player:sendCancelMessage("Fique num dos pisos ao lado do obelisco (o grupo inteiro, ate 5).")
		return true
	end
	item:remove(1)
	obelisco(true)
	for _, g in ipairs(grupo) do
		g[1]:teleportTo(g[2])
		g[2]:sendMagicEffect(CONST_ME_TELEPORT)
		g[1]:registerEvent("FolgaOtSoulPitJogador")
	end
	luta = {monstro = mt:name(), nomeBonito = mt:name(), onda = 0, vivos = {}, fim = os.time() + S.tempoLimite}
	proximaOnda()
	luta.checar = addEvent(conferir, 4500)
	return true
end
-- registra a acao em todos os soul cores (depois que a lista existe)
do
	local ids = {}
	for id = 17000, 23000 do
		local it = ItemType(id)
		if it and it:getId() ~= 0 and it:getName():find(" soul core") then
			ids[#ids + 1] = id
		end
	end
	for _, id in ipairs(ids) do
		usar:id(id)
	end
end
usar:register()

-- ------------------------------------------------------------------ comandos
local login = CreatureEvent("FolgaOtSoulPitLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtSoulPitJogador")
	player:registerEvent("FolgaOtAnimusLogout")
	return true
end
login:register()

local cmd = TalkAction("!animus")
function cmd.onSay(player, words, param)
	local t = carregarAnimus(player:getGuid())
	local l = {}
	for nome in pairs(t) do
		if nome ~= "n" then
			l[#l + 1] = nome
		end
	end
	table.sort(l)
	local linhas = {string.format("Animus Mastery: %d monstro(s), +%.1f%% de experiencia contra cada um.", t.n, folgaotAnimusBonus(player)), ""}
	for _, n in ipairs(l) do
		linhas[#linhas + 1] = "  " .. n
	end
	if #l == 0 then
		linhas[#linhas + 1] = "Nenhuma ainda. Junte soul cores (caem dos monstros) e use um no obelisco da Soul Pit (!tp soulpit)."
	end
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
cmd:register()
