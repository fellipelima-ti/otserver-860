--[[
	FolgaOt - Hazard dos Jardins Primais (Gnomprona Gardens do Tibia atual)

	A area dos Jardins Primais (monstros primais: Gore Horn, Mantosaurus, Sabretooth...) ja esta no mapa.
	Acesso: portal na cidade VIP (Rhyves), na sala do portal das hunts 8, ou pelo barco de Gnomprona.

	Nivel de hazard (0 a 12, comeca no 1): quanto maior, mais perigoso e mais recompensa.
	  Monstros: 7,5% de chance de critico (+50%, a cada 2 s no maximo), +2% de dano por nivel
	            e 0,85% por nivel de esquivar do seu golpe.
	  Voce:     +3,5% de experiencia por nivel e 4% por nivel de chance de loot extra.
	  Ao matar: chance de aparecer um ovo primal (pise nele logo; se demorar ele explode e,
	            se ninguem pisar, nasce um Fungosaurus) e, raramente, o Plunder Patriarch.
	Em grupo vale o menor nivel entre os membros que estao na area.
	Para subir o nivel maximo: derrote o boss The Primal Menace (portal no saguao de Gnomprona)
	jogando no seu nivel maximo. Durante a luta o boss chama feras primais que viram Fungosaurus.

	!hazard            mostra o seu nivel
	!hazard <nivel>    escolhe o nivel (de 0 ate o maximo que voce liberou)
]]

HAZARD = {
	nome = "Jardins Primais",
	areas = {
		{de = Position(33502, 32740, 13), ate = Position(33796, 32996, 15)}, -- os jardins
		{de = Position(1360, 1000, 7), ate = Position(1372, 1010, 7)},       -- sala do boss (bosses.lua)
	},
	maxNivel = 12,
	nivelInicial = 1,
	storageAtual = 48400, -- nivel escolhido (+1, para 0 = nunca escolheu)
	storageMax = 48401,   -- nivel maximo liberado
	-- valores do Canary (config.lua: hazard*)
	critChance = 750,     -- em 10.000
	critIntervalo = 2000, -- ms
	critMult = 25,        -- por nivel acima do 1, em 10.000
	danoMult = 200,       -- por nivel, em 10.000
	esquivaMult = 85,     -- por nivel, em 10.000
	xpMult = 3.5,         -- % por nivel
	lootMult = 4,         -- % por nivel
	ovoChance = 87,       -- por nivel, em 10.000
	ovoDano = 2000,       -- pisou depois disso: explode
	ovoNasce = 4000,      -- ninguem pisou: nasce o Fungosaurus
	ovoDanoPct = 5,       -- % da vida maxima (+500, +1% por nivel)
	ovoItem = 11370,
	ovoAid = 47963,
	plunderChance = 25,   -- por nivel, em 100.000
	-- acesso pela cidade VIP
	portalRhyves = Position(183, 380, 7),
	portalVolta = Position(33520, 32857, 14),
	chegadaRhyves = Position(182, 380, 7),
	voltaAid = 47964,
	hunt = 12, -- FOLGARIA_CAVERNAS[12] (portal com action id 47900 + 12)
	boss = "The Primal Menace",
}

local H = HAZARD
local ultimoCritico = {}  -- id do jogador -> ms
local naArea = {}         -- id do jogador -> true
local ovos = {}           -- "x,y,z" -> quando o ovo apareceu (ms)

local function chave(pos)
	return pos.x .. "," .. pos.y .. "," .. pos.z
end

function hazardNaArea(pos)
	for _, a in ipairs(H.areas) do
		if pos.z >= a.de.z and pos.z <= a.ate.z and pos.x >= a.de.x and pos.x <= a.ate.x and pos.y >= a.de.y and pos.y <= a.ate.y then
			return true
		end
	end
	return false
end

function hazardMaximo(player)
	return math.min(H.maxNivel, math.max(H.nivelInicial, player:getStorageValue(H.storageMax)))
end

function hazardNivel(player)
	local v = player:getStorageValue(H.storageAtual)
	if v <= 0 then
		return math.min(H.nivelInicial, hazardMaximo(player))
	end
	return math.min(v - 1, hazardMaximo(player))
end

-- pontos que valem agora: o nivel do jogador na area (em grupo, o menor dos membros na area)
local function pontos(player)
	if not hazardNaArea(player:getPosition()) then
		return 0
	end
	local p = hazardNivel(player)
	local party = player:getParty()
	if party then
		local membros = party:getMembers()
		membros[#membros + 1] = party:getLeader()
		for _, m in ipairs(membros) do
			if m and hazardNaArea(m:getPosition()) then
				p = math.min(p, hazardNivel(m))
			end
		end
	end
	return p
end
hazardPontos = pontos

-- o menor nivel entre quem bateu no monstro
local function pontosDoDano(monster)
	local menor, quem = nil, nil
	for cid, _ in pairs(monster:getDamageMap()) do
		local p = Player(cid)
		if p then
			local v = pontos(p)
			if not menor or v < menor then
				menor, quem = v, p
			end
		end
	end
	return menor or 0, quem
end

-- monstro de hazard: o que esta na area (nao summon)
-- (no onSpawn o monstro ainda nao tem id, por isso vale a posicao)
local function ehHazard(monster)
	return monster and monster:isMonster() and not monster:getMaster() and hazardNaArea(monster:getPosition())
end

local function marcar(monster)
	monster:registerEvent("FolgaOtHazardMonstro")
	monster:registerEvent("FolgaOtHazardMorte")
end

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	if hazardNaArea(position) then
		marcar(monster)
	end
	if monster:getName() == H.boss then
		monster:registerEvent("FolgaOtHazardBoss")
		monster:registerEvent("FolgaOtHazardBossPensar")
	end
	return true
end
nascer:register()

-- monstro batendo no jogador: critico e dano extra
local alvoJogador = CreatureEvent("FolgaOtHazardJogador")
function alvoJogador.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if not attacker or not attacker:isMonster() or primaryType == COMBAT_HEALING or primaryDamage + secondaryDamage <= 0
		or not ehHazard(attacker) then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local p = pontos(creature)
	if p <= 0 then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local fator = 1 + p * H.danoMult / 10000
	local agora = os.mtime()
	local id = creature:getId()
	if (ultimoCritico[id] or 0) + H.critIntervalo <= agora and math.random(10000) <= H.critChance then
		ultimoCritico[id] = agora
		fator = fator + (5000 + (p - 1) * H.critMult) / 10000
		creature:getPosition():sendMagicEffect(173)
		creature:say("CRITICO (Hazard)!", TALKTYPE_MONSTER_SAY)
	end
	return math.ceil(primaryDamage * fator), primaryType, math.ceil(secondaryDamage * fator), secondaryType
end
alvoJogador:register()

-- jogador batendo no monstro: esquiva
local alvoMonstro = CreatureEvent("FolgaOtHazardMonstro")
function alvoMonstro.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	if not attacker or not attacker:isPlayer() or primaryType == COMBAT_HEALING or primaryDamage + secondaryDamage <= 0 then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local p = pontos(attacker)
	if p > 0 and math.random(10000) <= p * H.esquivaMult then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		return 0, primaryType, 0, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
alvoMonstro:register()

-- experiencia
local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	if source and source:isMonster() and ehHazard(source) then
		local p = pontos(player)
		if p > 0 then
			return experiencia * (1 + p * H.xpMult / 100)
		end
	end
	return experiencia
end
xp:register()

-- loot extra: 4% por nivel de chance de sortear o loot mais uma vez
local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	if not ehHazard(monster) or configManager.getNumber(configKeys.RATE_LOOT) == 0 then
		return
	end
	local player = Player(corpse:getCorpseOwner())
	if not player or player:getStamina() <= 840 then
		return
	end
	local p = pontos(player)
	if p <= 0 then
		return
	end
	local chance = p * H.lootMult
	local vezes = math.floor(chance / 100)
	if math.random(100) <= chance % 100 then
		vezes = vezes + 1
	end
	for _ = 1, vezes do
		for _, lootItem in ipairs(monster:getType():getLoot()) do
			corpse:createLootItem(lootItem)
		end
	end
end
loot:register(-1)

-- ovo primal
local function nascerFungosaurus(pos)
	local tile = Tile(pos)
	local ovo = tile and tile:getItemById(H.ovoItem)
	ovos[chave(pos)] = nil
	if ovo and ovo:getActionId() == H.ovoAid then
		ovo:remove()
		local m = Game.createMonster("Fungosaurus", pos, false, true)
		if m then
			m:say("O ovo primal estoura e uma fera sai de dentro!", TALKTYPE_MONSTER_SAY)
		end
	end
end

function hazardCriarOvo(pos)
	local ovo = Game.createItem(H.ovoItem, 1, pos)
	if not ovo then
		return
	end
	ovo:setActionId(H.ovoAid)
	ovo:setAttribute(ITEM_ATTRIBUTE_NAME, "ovo primal")
	ovo:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Pise logo nele, antes que exploda ou choque.")
	ovos[chave(pos)] = os.mtime()
	pos:sendMagicEffect(CONST_ME_GREEN_RINGS)
	addEvent(nascerFungosaurus, H.ovoNasce, Position(pos.x, pos.y, pos.z))
end

local ovo = MoveEvent()
ovo:type("stepin")
function ovo.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	local tempo = os.mtime() - (ovos[chave(position)] or os.mtime())
	ovos[chave(position)] = nil
	if tempo >= H.ovoDano and tempo < H.ovoNasce then
		local p = math.max(pontos(player), 1)
		local dano = math.ceil(player:getMaxHealth() * H.ovoDanoPct / 100 * (100 + p) / 100) + 500
		player:sendCancelMessage("Voce pisou tarde demais no ovo primal e ele explodiu.")
		doTargetCombat(0, player, COMBAT_LIFEDRAIN, -dano, -dano, CONST_ME_DRAWBLOOD)
	else
		position:sendMagicEffect(CONST_ME_POFF)
	end
	item:remove()
	return true
end
ovo:aid(H.ovoAid)
ovo:register()

local function posLivre(perto)
	for _ = 1, 10 do
		local pos = Position(perto.x + math.random(-2, 2), perto.y + math.random(-2, 2), perto.z)
		local tile = Tile(pos)
		if tile and tile:getGround() and not tile:hasProperty(CONST_PROP_BLOCKSOLID) and not tile:hasFlag(TILESTATE_PROTECTIONZONE)
			and tile:getCreatureCount() == 0 then
			return pos
		end
	end
	return Position(perto.x, perto.y, perto.z)
end

local morte = CreatureEvent("FolgaOtHazardMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local monster = creature:isMonster() and creature or nil
	if not monster or monster:getName() == H.boss or monster:getName() == "Fungosaurus" or monster:getName() == "Plunder Patriarch" then
		return true
	end
	local p = pontosDoDano(monster)
	if p < 1 then
		return true
	end
	local pos = creature:getPosition()
	if math.random(10000) <= p * H.ovoChance then
		hazardCriarOvo(posLivre(pos))
	elseif math.random(100000) <= p * H.plunderChance then
		local m = Game.createMonster("Plunder Patriarch", posLivre(pos), false, true)
		if m then
			m:say("O Plunder Patriarch se levanta das cinzas!", TALKTYPE_MONSTER_SAY)
		end
	end
	return true
end
morte:register()

-- boss: chama feras primais (que viram Fungosaurus em 20 s) e ovos; ao morrer, sobe o nivel maximo
local FERAS = {"Emerald Tortoise", "Gore Horn", "Gorerilla", "Headpecker", "Hulking Prehemoth", "Mantosaurus",
	"Nighthunter", "Noxious Ripptor", "Sabretooth", "Stalking Stalk", "Sulphider"}
local bosses = {} -- id -> {centro, proxFera, proxOvo, feras = {{id, criada}}}

local function pontosDoBoss(monster)
	local menor = nil
	for cid, _ in pairs(monster:getDamageMap()) do
		local p = Player(cid)
		if p then
			local v = hazardNivel(p)
			menor = math.min(menor or v, v)
		end
	end
	return menor or H.nivelInicial
end

local function intervalo(base, monster, p)
	local faltando = math.floor((monster:getMaxHealth() - monster:getHealth()) / monster:getMaxHealth() * 10)
	return base * (0.98 ^ faltando) * (0.985 ^ p)
end

local function quantos(base, cresce, maximo, p)
	return math.min(maximo, math.floor(base * (cresce ^ p) + (math.random() - 0.5)))
end

local function avisoNascer(pos, fn)
	for i = 1, 3 do
		addEvent(function() pos:sendMagicEffect(CONST_ME_TELEPORT) end, i * 1000)
	end
	addEvent(fn, 3000, pos)
end

local pensar = CreatureEvent("FolgaOtHazardBossPensar")
function pensar.onThink(creature, interval)
	local m = creature:isMonster() and creature or nil
	if not m then
		return true
	end
	local id = m:getId()
	local agora = os.time()
	local b = bosses[id]
	if not b then
		local c = m:getPosition()
		b = {centro = Position(c.x, c.y, c.z), proxFera = agora + 10, proxOvo = agora + 20, feras = {}}
		bosses[id] = b
	end
	local p = pontosDoBoss(m)
	if agora >= b.proxFera then
		for _ = 1, quantos(4, 1.05, 6, p) do
			avisoNascer(posLivre(Position(b.centro.x + math.random(-4, 4), b.centro.y + math.random(-3, 3), b.centro.z)), function(pos)
				if not Monster(id) then return end
				local f = Game.createMonster(FERAS[math.random(#FERAS)], pos, false, true)
				if f then
					b.feras[#b.feras + 1] = {f:getId(), os.time()}
				end
			end)
		end
		b.proxFera = agora + intervalo(30, m, p)
	end
	if agora >= b.proxOvo then
		for _ = 1, quantos(2, 1.1, 4, p) do
			avisoNascer(posLivre(Position(b.centro.x + math.random(-4, 4), b.centro.y + math.random(-3, 3), b.centro.z)), function(pos)
				if Monster(id) then hazardCriarOvo(pos) end
			end)
		end
		b.proxOvo = agora + intervalo(30, m, p)
	end
	local restam = {}
	for _, f in ipairs(b.feras) do
		local fera = Monster(f[1])
		if fera and fera:getHealth() > 0 then
			if agora - f[2] > 20 then
				local pos = fera:getPosition()
				fera:remove()
				Game.createMonster("Fungosaurus", pos, false, true)
			else
				restam[#restam + 1] = f
			end
		end
	end
	b.feras = restam
	return true
end
pensar:register()

local bossMorte = CreatureEvent("FolgaOtHazardBoss")
function bossMorte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local monster = creature:isMonster() and creature or nil
	bosses[creature:getId()] = nil
	if not monster then
		return true
	end
	local p = pontosDoBoss(monster)
	for cid, _ in pairs(monster:getDamageMap()) do
		local player = Player(cid)
		if player then
			local max = hazardMaximo(player)
			if max == p and max < H.maxNivel then
				player:setStorageValue(H.storageMax, max + 1)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Hazard] Voce liberou o hazard nivel %d! Use !hazard %d para jogar nele.", max + 1, max + 1))
				player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_RED)
			elseif max > p then
				player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Hazard] A luta foi no nivel %d. Para liberar o nivel %d, derrote o boss no nivel %d (o seu maximo).", p, max + 1, max))
			end
		end
	end
	return true
end
bossMorte:register()



-- avisa ao entrar e sair da area
local vigia = GlobalEvent("FolgaOtHazardArea")
function vigia.onThink(interval)
	for _, player in ipairs(Game.getPlayers()) do
		local id = player:getId()
		local dentro = hazardNaArea(player:getPosition())
		if dentro and not naArea[id] then
			naArea[id] = true
			local n = hazardNivel(player)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Hazard] Voce entrou nos %s: hazard nivel %d de %d liberados (!hazard).%s",
				H.nome, n, hazardMaximo(player), n > 0 and string.format(" Monstros +%d%% de dano; voce +%.1f%% de XP e %d%% de chance de loot extra.", n * 2, n * H.xpMult, n * H.lootMult) or ""))
		elseif not dentro and naArea[id] then
			naArea[id] = nil
		end
	end
	return true
end
vigia:interval(2000)
vigia:register()

local cmd = TalkAction("!hazard")
cmd:separator(" ")
function cmd.onSay(player, words, param)
	local max = hazardMaximo(player)
	local n = tonumber(param)
	if n then
		n = math.floor(n)
		if n < 0 or n > max then
			player:sendCancelMessage(string.format("Escolha um nivel de 0 a %d. Para liberar mais, derrote o %s no seu nivel maximo.", max, H.boss))
			return false
		end
		player:setStorageValue(H.storageAtual, n + 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Hazard] Nivel de hazard: %d.", n))
		return false
	end
	local atual = hazardNivel(player)
	player:showTextDialog(H.ovoItem, table.concat({
		"Hazard - " .. H.nome,
		"",
		string.format("Seu nivel: %d (maximo liberado: %d de %d).", atual, max, H.maxNivel),
		"Escolha com !hazard <nivel> (0 desliga).",
		"",
		"Em cada nivel:",
		"- monstros: +2% de dano, 7,5% de chance de critico e 0,85% de esquivar;",
		"- voce: +3,5% de experiencia e 4% de chance de loot extra;",
		"- ao matar: chance de ovo primal (pise logo nele!) e, raramente, o Plunder Patriarch.",
		"Em grupo vale o menor nivel dos membros na area.",
		"",
		"Acesso: portal na cidade VIP (Rhyves, na sala do portal da hunt 8) ou barco de Gnomprona.",
		string.format("Para liberar o proximo nivel: derrote o %s (portal no saguao de Gnomprona) jogando no seu nivel maximo.", H.boss),
	}, "\n"))
	return false
end
cmd:register()

local login = CreatureEvent("FolgaOtHazardLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtHazardJogador")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtHazardLogout")
function logout.onLogout(player)
	ultimoCritico[player:getId()] = nil
	naArea[player:getId()] = nil
	return true
end
logout:register()

-- portais: Rhyves -> saguao de Gnomprona (hunt VIP 12, cavernas.lua) e a volta
local function portal(pos, aid, descricao)
	local tile = Tile(pos)
	if not tile then
		print(">> [Hazard] posicao do portal nao existe: " .. pos.x .. "," .. pos.y .. "," .. pos.z)
		return
	end
	local item = tile:getItemById(1387) or Game.createItem(1387, 1, pos)
	if item then
		item:setActionId(aid)
		item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, descricao)
	end
end

local iniciar = GlobalEvent("FolgaOtHazardPortais")
function iniciar.onStartup()
	local c = FOLGARIA_CAVERNAS[H.hunt]
	local bueiro = FOLGARIA_BUEIROS and FOLGARIA_BUEIROS[H.hunt]
	if bueiro then
		-- entrada pelo bueiro (cavernas.lua); a volta e corda ou exani tera no lugar do antigo portal de volta
		local tile = Tile(H.portalVolta)
		local chao = tile and tile:getGround()
		if chao then
			chao:transform(384)
			chao:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Use uma corda ou exani tera para voltar ao bueiro de Rhyves.")
			FOLGARIA_SAIDAS_CORDA[H.portalVolta.x .. "," .. H.portalVolta.y .. "," .. H.portalVolta.z] = bueiro.volta
		end
		return true
	end
	portal(H.portalRhyves, 47900 + H.hunt, string.format("Portal VIP para %s (level %d+).", c.nome, c.level))
	portal(H.portalVolta, H.voltaAid, "Portal de volta para Rhyves (cidade VIP).")
	return true
end
iniciar:register()

local volta = MoveEvent()
volta:type("stepin")
function volta.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if player then
		player:teleportTo(H.chegadaRhyves)
		H.chegadaRhyves:sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end
volta:aid(H.voltaAid)
volta:register()
