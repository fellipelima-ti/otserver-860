--[[
	FolgaOt - Arena de PvP (duelo 1x1, ninguem perde nada)
	  !duelo <nome>     desafia um jogador (os dois em protection zone, sem battle)
	  !duelo aceitar    aceita o desafio;  !duelo recusar  recusa
	  !duelo            mostra as suas vitorias e derrotas
	Os dois vao para uma sala da arena (criada pelo servidor ao ligar). Ninguem morre: quando a vida de um chega a zero,
	o outro vence. No fim os dois sao curados, ficam sem skull e voltam para onde estavam. Limite de 5 minutos (empate).
	Ranking no site (Rankings do FolgaOt -> Arena), tabela folgaot_duelos.
]]

local ARENA = {
	salas = 4,
	x0 = 1000, y0 = 1030, z = 7, largura = 9, altura = 7, distancia = 20,
	piso = 407,
	duracao = 5 * 60,      -- segundos
	convite = 60,          -- segundos para aceitar
	levelMin = 20,
}
local BRASEIRO = 1484

local convites = {} -- [guid do desafiado] = {de = guid, nome = string, quando = os.time()}
local duelos = {}   -- [sala] = {a = guid, b = guid, voltaA = pos, voltaB = pos, fim = os.time, evento}
local emDuelo = {}  -- [guid] = sala

local function sala(i)
	local x = ARENA.x0 + (i - 1) * ARENA.distancia
	return {de = Position(x, ARENA.y0, ARENA.z), ate = Position(x + ARENA.largura - 1, ARENA.y0 + ARENA.altura - 1, ARENA.z)}
end

local function naArena(pos)
	if pos.z ~= ARENA.z or pos.y < ARENA.y0 or pos.y >= ARENA.y0 + ARENA.altura then
		return false
	end
	for i = 1, ARENA.salas do
		local s = sala(i)
		if pos.x >= s.de.x and pos.x <= s.ate.x then
			return true
		end
	end
	return false
end

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_duelos` (
		`player_id` int NOT NULL, `vitorias` int NOT NULL DEFAULT 0, `derrotas` int NOT NULL DEFAULT 0, `empates` int NOT NULL DEFAULT 0,
		PRIMARY KEY (`player_id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	for i = 1, ARENA.salas do
		local s = sala(i)
		for x = s.de.x, s.ate.x do
			for y = s.de.y, s.ate.y do
				local pos = Position(x, y, ARENA.z)
				local tile = Game.createTile(pos)
				if tile and not tile:getGround() then
					Game.createItem(ARENA.piso, 1, pos)
				end
				if tile and tile.setFlag then
					tile:setFlag(TILESTATE_PVPZONE) -- zona de PvP: o modo seguro nao atrapalha e ninguem ganha skull
				end
			end
		end
		for _, c in ipairs({{s.de.x, s.de.y}, {s.ate.x, s.de.y}, {s.de.x, s.ate.y}, {s.ate.x, s.ate.y}}) do
			Game.createItem(BRASEIRO, 1, Position(c[1], c[2], ARENA.z))
		end
	end
end

local function contar(guid, campo)
	db.query(string.format("INSERT INTO `folgaot_duelos` (`player_id`, `%s`) VALUES (%d, 1) ON DUPLICATE KEY UPDATE `%s` = `%s` + 1",
		campo, guid, campo, campo))
end

local function restaurar(p, volta)
	if not p then
		return
	end
	p:addHealth(p:getMaxHealth())
	p:addMana(p:getMaxMana())
	p:setSkull(SKULL_NONE)
	p:setSkullTime(0)
	p:removeCondition(CONDITION_INFIGHT)
	p:unregisterEvent("FolgaOtArenaMorte")
	p:teleportTo(volta)
	volta:sendMagicEffect(CONST_ME_TELEPORT)
end

-- vencedor: guid de quem venceu (nil = empate)
local function terminar(i, vencedor)
	local d = duelos[i]
	if not d then
		return
	end
	duelos[i] = nil
	emDuelo[d.a], emDuelo[d.b] = nil, nil
	if d.evento then
		stopEvent(d.evento)
	end
	local pa, pb = Player(d.a), Player(d.b)
	local na, nb = pa and pa:getName() or "?", pb and pb:getName() or "?"
	if not vencedor and d.aoTerminar then
		-- torneio nao tem empate: vence quem tiver mais vida (em %); quem saiu perde
		local va = pa and pa:getHealth() / math.max(1, pa:getMaxHealth()) or -1
		local vb = pb and pb:getHealth() / math.max(1, pb:getMaxHealth()) or -1
		vencedor = va >= vb and d.a or d.b
	end
	if vencedor then
		local perdedor = vencedor == d.a and d.b or d.a
		contar(vencedor, "vitorias")
		contar(perdedor, "derrotas")
		local nv = vencedor == d.a and na or nb
		local np = vencedor == d.a and nb or na
		Game.broadcastMessage(string.format("[Arena] %s venceu o duelo contra %s!", nv, np), MESSAGE_STATUS_DEFAULT)
	else
		contar(d.a, "empates")
		contar(d.b, "empates")
		for _, p in ipairs({pa, pb}) do
			if p then
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Arena] O tempo acabou: empate.")
			end
		end
	end
	restaurar(pa, d.voltaA)
	restaurar(pb, d.voltaB)
	if d.aoTerminar then
		d.aoTerminar(vencedor, vencedor == d.a and d.b or d.a)
	end
end

-- ninguem morre na arena: a vida chegou a zero, o outro vence
local morte = CreatureEvent("FolgaOtArenaMorte")
function morte.onPrepareDeath(creature, killer)
	local p = creature:getPlayer()
	local i = p and emDuelo[p:getGuid()]
	if not i then
		return true
	end
	local d = duelos[i]
	local vencedor = d.a == p:getGuid() and d.b or d.a
	p:addHealth(p:getMaxHealth())
	addEvent(terminar, 100, i, vencedor)
	return false
end
morte:register()

local function salaLivre()
	for i = 1, ARENA.salas do
		if not duelos[i] then
			return i
		end
	end
	return nil
end

local function podeDuelar(p)
	if p:getLevel() < ARENA.levelMin then
		return false, string.format("Precisa de level %d para duelar.", ARENA.levelMin)
	end
	if emDuelo[p:getGuid()] then
		return false, p:getName() .. " ja esta num duelo."
	end
	if not Tile(p:getPosition()):hasFlag(TILESTATE_PROTECTIONZONE) then
		return false, p:getName() .. " precisa estar em protection zone (templo, depot...)."
	end
	if p:isPzLocked() or p:getCondition(CONDITION_INFIGHT) then
		return false, p:getName() .. " esta com battle."
	end
	return true
end

local function comecar(pa, pb, aoTerminar)
	local i = salaLivre()
	if not i then
		return false, "Todas as salas da arena estao ocupadas. Tente daqui a pouco."
	end
	local s = sala(i)
	local cy = math.floor((s.de.y + s.ate.y) / 2)
	local d = {a = pa:getGuid(), b = pb:getGuid(), voltaA = pa:getPosition(), voltaB = pb:getPosition(), aoTerminar = aoTerminar}
	duelos[i] = d
	emDuelo[d.a], emDuelo[d.b] = i, i
	for _, p in ipairs({pa, pb}) do
		p:registerEvent("FolgaOtArenaMorte")
		p:addHealth(p:getMaxHealth())
		p:addMana(p:getMaxMana())
	end
	pa:teleportTo(Position(s.de.x + 1, cy, ARENA.z))
	pb:teleportTo(Position(s.ate.x - 1, cy, ARENA.z))
	pa:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	pb:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	for _, p in ipairs({pa, pb}) do
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Arena] Duelo: %s x %s! Ninguem perde nada. Vence quem zerar a vida do outro (limite de %d minutos).",
			pa:getName(), pb:getName(), ARENA.duracao / 60))
	end
	d.evento = addEvent(terminar, ARENA.duracao * 1000, i, nil)
	return true
end

-- usado pelo torneio da arena (torneio_arena.lua): duelo sem convite; aoTerminar(vencedorGuid, perdedorGuid)
function folgaotArenaDuelo(pa, pb, aoTerminar)
	return comecar(pa, pb, aoTerminar)
end

function folgaotArenaSalaLivre()
	return salaLivre() ~= nil
end

function folgaotEmDuelo(guid)
	return emDuelo[guid] ~= nil
end

-- quem cair (deslogar) dentro da arena volta para o templo
local login = CreatureEvent("FolgaOtArenaLogin")
function login.onLogin(player)
	if naArena(player:getPosition()) and not emDuelo[player:getGuid()] then
		player:teleportTo(player:getTown():getTemplePosition())
	end
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtArenaLogout")
function logout.onLogout(player)
	local i = emDuelo[player:getGuid()]
	if i then
		player:sendCancelMessage("Voce nao pode sair durante um duelo.")
		return false
	end
	return true
end
logout:register()

local iniciar = GlobalEvent("FolgaOtArenaInstalar")
function iniciar.onStartup()
	instalar()
	return true
end
iniciar:register()

local cmd = TalkAction("!duelo")
function cmd.onSay(player, words, param)
	local arg = param:gsub("^%s+", ""):gsub("%s+$", "")
	local guid = player:getGuid()
	if arg:lower() == "aceitar" then
		local c = convites[guid]
		convites[guid] = nil
		if not c or os.time() - c.quando > ARENA.convite then
			player:sendCancelMessage("Voce nao tem desafio para aceitar (o convite vale 1 minuto).")
			return false
		end
		local desafiante = Player(c.de)
		if not desafiante then
			player:sendCancelMessage(c.nome .. " nao esta mais online.")
			return false
		end
		for _, p in ipairs({player, desafiante}) do
			local ok, msg = podeDuelar(p)
			if not ok then
				player:sendCancelMessage(msg)
				desafiante:sendCancelMessage(msg)
				return false
			end
		end
		local ok, msg = comecar(desafiante, player)
		if not ok then
			player:sendCancelMessage(msg)
			desafiante:sendCancelMessage(msg)
		end
		return false
	elseif arg:lower() == "recusar" then
		local c = convites[guid]
		convites[guid] = nil
		if c and Player(c.de) then
			Player(c.de):sendTextMessage(MESSAGE_INFO_DESCR, "[Arena] " .. player:getName() .. " recusou o seu desafio.")
		end
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Arena] Desafio recusado.")
		return false
	elseif arg == "" then
		local r = db.storeQuery("SELECT `vitorias`, `derrotas`, `empates` FROM `folgaot_duelos` WHERE `player_id` = " .. guid)
		local v, dd, e = 0, 0, 0
		if r then
			v, dd, e = result.getNumber(r, "vitorias"), result.getNumber(r, "derrotas"), result.getNumber(r, "empates")
			result.free(r)
		end
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Arena] Suas lutas: %d vitorias, %d derrotas, %d empates. Desafie alguem: !duelo <nome>.", v, dd, e))
		return false
	end
	local alvo = Player(arg)
	if not alvo or alvo == player then
		player:sendCancelMessage("Jogador nao encontrado (precisa estar online).")
		return false
	end
	local ok, msg = podeDuelar(player)
	if not ok then
		player:sendCancelMessage(msg)
		return false
	end
	if alvo:getLevel() < ARENA.levelMin or emDuelo[alvo:getGuid()] then
		player:sendCancelMessage(alvo:getName() .. " nao pode duelar agora.")
		return false
	end
	convites[alvo:getGuid()] = {de = guid, nome = player:getName(), quando = os.time()}
	alvo:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Arena] %s (level %d) desafiou voce para um duelo! Ninguem perde nada. Responda em 1 minuto: !duelo aceitar ou !duelo recusar",
		player:getName(), player:getLevel()))
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Arena] Desafio enviado para " .. alvo:getName() .. ". Ele tem 1 minuto para aceitar.")
	return false
end
cmd:separator(" ")
cmd:register()
