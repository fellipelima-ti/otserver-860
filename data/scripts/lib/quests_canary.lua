--[[
	FolgaOt - suporte aos scripts de quest portados do Canary (data/scripts/quests_canary, tools/portar_quests_canary.py)

	No Canary as alavancas, pisos e portais das quests recebem um unique/action id por tabela ao ligar.
	Aqui cada um desses ids vira um action id nosso (QC_POS, em quests_canary_dados.lua), colocado no item
	certo de cada posicao quando o servidor liga. Os scripts registram pelo id do Canary (QC.uid_A, QC.aid_M...)
	e leem o id do Canary do item pela posicao (QC.uid_of / QC.aid_of).
	Tambem traz as funcoes do Canary que o nosso servidor nao tem (Position:hasItem, roomIsOccupied...).
]]

QC = QC or {pendentes = {}, porPos = {}, avisos = 0}

local function chave(p)
	return p.x .. "," .. p.y .. "," .. p.z
end

-- id do Canary que nao tem objeto nem no mapa do Canary (a acao ja vinha quebrada la). Se o evento ficar sem nenhum
-- objeto, ganha ao registrar um action id que nenhum item usa (para o TFS nao reclamar) e entra na lista QC.semObjeto,
-- mostrada uma vez ao ligar
QC.semObjeto = QC.semObjeto or {}
QC.aidVazio = QC.aidVazio or 46900
local faltando, ligados = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})
local function vazio(ev)
	if faltando[ev] and not ligados[ev] then
		QC.aidVazio = QC.aidVazio + 1
		ev:aid(QC.aidVazio)
		QC.semObjeto[#QC.semObjeto + 1] = faltando[ev]
		faltando[ev] = nil
	end
end
for _, classe in ipairs(QC.registroTrocado and {} or {Action, MoveEvent}) do
	QC.registroTrocado = true
	local original = classe.register
	classe.register = function(self, ...)
		vazio(self)
		return original(self, ...)
	end
end
-- registra um evento pelo id do Canary
local function ligar(ev, tipo, kind, ...)
	local algum = false
	for _, id in ipairs({...}) do
		if QC_POS and QC_POS[kind .. ":" .. tostring(id)] then
			algum = true
		end
	end
	if algum then
		ligados[ev] = true
	elseif not faltando[ev] then
		faltando[ev] = kind .. ":" .. table.concat({...}, "/")
	end
	for _, id in ipairs({...}) do
		local k = kind .. ":" .. tostring(id)
		local e = QC_POS and QC_POS[k]
		if e then
			ev:aid(e.aid)
			for _, par in ipairs(e.pos) do
				QC.pendentes[#QC.pendentes + 1] = {pos = par[1], esperado = par[2], aid = e.aid, tipo = tipo, kind = kind, id = id}
			end
		end
	end
end

function QC.uid_A(ev, ...) ligar(ev, "A", "uid", ...) end
function QC.aid_A(ev, ...) ligar(ev, "A", "aid", ...) end
function QC.uid_M(ev, ...) ligar(ev, "M", "uid", ...) end
function QC.aid_M(ev, ...) ligar(ev, "M", "aid", ...) end

-- Action:position(p) do Canary: action id nosso pela posicao
QC.aidLivre = 44999
function QC.pos_A(ev, p)
	QC.aidLivre = QC.aidLivre + 1
	ev:aid(QC.aidLivre)
	QC.pendentes[#QC.pendentes + 1] = {pos = Position(p.x, p.y, p.z), esperado = 0, aid = QC.aidLivre, tipo = "A", kind = "pos", id = chave(p)}
end
function QC.pos_M(ev, p) ev:position(p) end

-- id do Canary do item (pela posicao)
function QC.uid_of(item)
	local e = item and QC.porPos[chave(item:getPosition())]
	return e and e.uid or 0
end
function QC.aid_of(item)
	local e = item and QC.porPos[chave(item:getPosition())]
	return e and e.aid or (item and item:getActionId() or 0)
end

-- Game.getStorageValue do Canary devolve -1 quando nao tem valor
function QC.gsv(key)
	local v = Game.getStorageValue(key)
	return v == nil and -1 or v
end

local function escolherItem(tile, esperado, tipo)
	if esperado and esperado > 0 then
		local ground = tile:getGround()
		if ground and ground:getId() == esperado then
			return ground
		end
		local it = tile:getItemById(esperado)
		if it then
			return it
		end
	end
	if tipo == "M" then
		local items = tile:getItems() or {}
		for i = #items, 1, -1 do
			local it = items[i]
			local t = it:getType()
			if it:isTeleport() or t:isMagicField() then
				return it
			end
		end
		return tile:getGround()
	end
	return tile:getTopDownItem() or tile:getTopTopItem() or tile:getGround()
end

-- alavancas: a solta e a puxada sao o mesmo objeto (o nosso mapa as vezes tem a outra posicao)
local PAR = {[1945] = 1946, [1946] = 1945, [10029] = 10030, [10030] = 10029, [10044] = 10045, [10045] = 10044, [9825] = 9826, [9826] = 9825}

local function acharPerto(pos, esperado)
	for _, id in ipairs({esperado, PAR[esperado]}) do
		for dx = -1, 1 do
			for dy = -1, 1 do
				local t2 = Tile(Position(pos.x + dx, pos.y + dy, pos.z))
				local it2 = t2 and (t2:getItemById(id) or (t2:getGround() and t2:getGround():getId() == id and t2:getGround()))
				if it2 then
					return it2
				end
			end
		end
	end
	return nil
end

-- objeto do Canary que falta no nosso mapa: cria no piso se ele existir e estiver livre (nao cria dentro de rocha/parede)
local function criarFaltando(pos, esperado)
	local tile = Tile(pos)
	if not tile or not tile:getGround() or not ItemType(esperado):getId() or ItemType(esperado):getId() == 0 then
		return nil
	end
	if tile:hasFlag(TILESTATE_BLOCKSOLID) then
		-- pode em cima de balcao/mesa (maquinas do Canary ficam sobre balcoes), nao em parede ou rocha
		local ground = tile:getGround()
		local barco = ItemType(esperado):getName():lower():find("boat")
		if ground and ItemType(ground:getId()):isBlocking() and not barco then
			return nil
		end
		for _, it in ipairs(tile:getItems() or {}) do
			local n = it:getName():lower()
			if ItemType(it:getId()):isBlocking() and not (n:find("counter") or n:find("table")) then
				return nil
			end
		end
	end
	return Game.createItem(esperado, 1, pos)
end

-- o GlobalEvent que liga os pontos fica em data/scripts/quests_canary/ligar_pontos.lua
function QC.ligarPontos()
	local ok, faltou, diferentes, criados = 0, {}, {}, 0
	for _, p in ipairs(QC.pendentes) do
		local tile = Tile(p.pos)
		local item = tile and escolherItem(tile, p.esperado, p.tipo)
		-- o item esperado (alavanca, chama...) as vezes esta um piso ao lado no nosso mapa
		if p.esperado > 0 and (not item or item:getId() ~= p.esperado) then
			local achou = acharPerto(p.pos, p.esperado)
			-- Action: cria o objeto; MoveEvent: so se for teleport (portais do Canary que o nosso mapa nao tem)
			if not achou and (p.tipo == "A" or ItemType(p.esperado):getType() == ITEM_TYPE_TELEPORT) then
				achou = criarFaltando(p.pos, p.esperado)
				if achou then
					criados = criados + 1
				end
			end
			if achou and achou:getId() ~= p.esperado and PAR[p.esperado] == achou:getId() then
				achou:transform(p.esperado) -- alavanca puxada no nosso mapa: volta para a posicao que o script espera
			end
			if achou then
				item = achou
				p.pos = achou:getPosition()
			elseif p.tipo == "A" then
				diferentes[#diferentes + 1] = string.format("%s:%s em %d,%d,%d", p.kind, tostring(p.id), p.pos.x, p.pos.y, p.pos.z)
			end
		end
		if item then
			item:setActionId(p.aid)
			local k = chave(p.pos)
			QC.porPos[k] = QC.porPos[k] or {}
			if p.kind == "uid" then
				QC.porPos[k].uid = p.id
			elseif p.kind == "aid" then
				QC.porPos[k].aid = p.id
			end
			ok = ok + 1
		else
			faltou[#faltou + 1] = p.kind .. ":" .. tostring(p.id)
		end
	end
	if #QC.semObjeto > 0 then
		print(string.format(">> [Quests do Canary] %d acoes sem objeto nem no mapa do Canary (ja quebradas la): %s", #QC.semObjeto, table.concat(QC.semObjeto, ", ")))
	end
	print(string.format(">> [Quests do Canary] %d pontos de quest ligados (%d objetos do Canary criados no nosso mapa)%s", ok, criados, #faltou > 0 and (" (sem piso: " .. table.concat(faltou, ", ") .. ")") or ""))
	if #diferentes > 0 then
		print(">> [Quests do Canary] alavanca/objeto do Canary que nao existe no nosso mapa: " .. table.concat(diferentes, "; "))
	end
	return true
end

-- ===== funcoes do Canary que o nosso servidor nao tem =====

if not Creature.getPlayer then
	function Creature:getPlayer() return self:isPlayer() and self or nil end
end
if not Creature.getMonster then
	function Creature:getMonster() return self:isMonster() and self or nil end
end
if not Vocation.getBaseId then
	function Vocation:getBaseId()
		local v = self
		while v:getDemotion() do
			v = v:getDemotion()
		end
		return v:getId()
	end
end
VOCATION = VOCATION or {BASE_ID = {NONE = 0, SORCERER = 1, DRUID = 2, PALADIN = 3, KNIGHT = 4}}

function Position:getTile() return Tile(self) end

if not Tile.relocateTo then
	-- leva criaturas e itens soltos do piso para outra posicao (ponte levadica da POI)
	function Tile:relocateTo(toPos)
		for _, c in ipairs(self:getCreatures() or {}) do
			c:teleportTo(toPos, true)
		end
		for _, it in ipairs(self:getItems() or {}) do
			if it:getType():isMovable() then
				it:moveTo(toPos)
			end
		end
		return true
	end
end

function Position:hasItem(itemId)
	local tile = Tile(self)
	return tile and tile:getItemById(itemId) and true or false
end

function Position:removeItem(itemId, effect)
	local tile = Tile(self)
	local thing = tile and tile:getItemById(itemId)
	if thing then
		thing:remove(1)
		if effect then self:sendMagicEffect(effect) end
	end
	return true
end

function Position:createItem(itemId, effect)
	local tile = Tile(self)
	if tile and not tile:getItemById(itemId) then
		Game.createItem(itemId, 1, self)
		if effect then self:sendMagicEffect(effect) end
	end
	return true
end

function Position:transformItem(itemId, itemTransform, effect)
	local tile = Tile(self)
	local thing = tile and tile:getItemById(itemId)
	if thing then
		thing:transform(itemTransform)
		if effect then self:sendMagicEffect(effect) end
	end
end

function Position.revertItem(positionCreateItem, itemIdCreate, positionTransform, itemId, itemTransform, effect)
	if positionTransform then
		local tile = Tile(positionTransform)
		local lever = tile and tile:getItemById(itemId)
		if lever then
			lever:transform(itemTransform)
		end
	end
	local tile = Tile(positionCreateItem)
	if tile and not tile:getItemById(itemIdCreate) then
		Game.createItem(itemIdCreate, 1, positionCreateItem)
		if effect then Position(positionCreateItem):sendMagicEffect(effect) end
	end
end

function Position.hasCreatureInArea(fromPosition, toPosition, removeCreatures, removePlayer, teleportTo)
	for x = fromPosition.x, toPosition.x do
		for y = fromPosition.y, toPosition.y do
			for z = fromPosition.z, toPosition.z do
				local tile = Tile(Position(x, y, z))
				for _, c in ipairs(tile and tile:getCreatures() or {}) do
					if removeCreatures then
						if removePlayer and c:isPlayer() then
							c:teleportTo(teleportTo)
						elseif c:isMonster() then
							c:remove()
						end
					end
				end
			end
		end
	end
end

if not roomIsOccupied then
	function roomIsOccupied(centerPosition, onlyPlayers, rangeX, rangeY)
		return #Game.getSpectators(centerPosition, false, onlyPlayers, rangeX, rangeX, rangeY, rangeY) ~= 0
	end
end

if not onDeathForDamagingPlayers then
	function onDeathForDamagingPlayers(creature, func)
		for key, _ in pairs(creature:getDamageMap()) do
			local player = Player(key)
			if player then
				func(creature, player)
			end
		end
	end
end

if not Creature.checkCreatureInsideDoor then
	function Creature.checkCreatureInsideDoor(player, toPosition)
		local tile = Tile(toPosition)
		if not tile then
			player:sendCancelMessage(RETURNVALUE_NOTPOSSIBLE)
			return true
		end
		local creature = tile:getTopCreature()
		if creature then
			local destino = Position(toPosition.x + 1, toPosition.y, toPosition.z)
			creature:teleportTo(destino, true)
		end
		return false
	end
end

-- ===== BossLever do Canary (versao FolgaOt): alavanca de boss com pisos para o grupo =====
-- config: boss {name, position}, requiredLevel, playerPositions {{pos, teleport, effect}}, monsters, specPos {from, to},
--         exit, timeToFightAgain (segundos, padrao 20 h), timeToDefeat (segundos, padrao 30 min), minPlayers, onUseExtra
local BL = {}
BL.__index = BL

local function blStorage(nome)
	local h = 0
	for i = 1, #nome do
		h = (h * 31 + nome:byte(i)) % 100
	end
	return 47100 + h -- espera de cada boss (47100 a 47199)
end

local function blNaArea(area, pos)
	return pos.z >= area.from.z and pos.z <= area.to.z and pos.x >= area.from.x and pos.x <= area.to.x and pos.y >= area.from.y and pos.y <= area.to.y
end

local function blTexto(seg)
	local h, m = math.floor(seg / 3600), math.floor(seg % 3600 / 60)
	return h > 0 and string.format("%dh%02dmin", h, m) or string.format("%d min", math.max(1, m))
end

function BossLever(config)
	local o = setmetatable({cfg = config, acao = Action()}, BL)
	local self = o
	function o.acao.onUse(player, item, fromPosition, target, toPosition, isHotkey)
		return self:onUse(player, item)
	end
	return o
end

function BL:position(p) QC.pos_A(self.acao, p) end
-- zona da sala do boss (Canary: "boss." + nome em minusculas com "-" no lugar dos espacos), area = specPos
function BL:getZone()
	if not Zone then return nil end
	local nome = (self.cfg.boss and self.cfg.boss.name or "boss"):lower():gsub(" ", "-")
	local z = Zone("boss." .. nome)
	if self.cfg.specPos then
		z:addArea(self.cfg.specPos.from, self.cfg.specPos.to)
		if self.cfg.exit then z:setRemoveDestination(self.cfg.exit) end
	end
	return z
end
function BL:uid(id) QC.uid_A(self.acao, id) end
function BL:aid(id) QC.aid_A(self.acao, id) end
function BL:register()
	self:getZone() -- a zona da sala do boss (o Canary cria ao registrar; os encontros usam)
	self.acao:register()
end

function BL:onUse(player, item)
	local c = self.cfg
	local nome = c.boss and c.boss.name or "boss"
	local grupo = {}
	for i, p in ipairs(c.playerPositions or {}) do
		local tile = Tile(p.pos)
		local cr = tile and tile:getTopCreature()
		if cr and cr:isPlayer() then
			grupo[#grupo + 1] = {player = cr, destino = p.teleport, efeito = p.effect}
		elseif i == 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Fique no primeiro piso ao lado da alavanca.")
			return true
		end
	end
	if #grupo < (c.minPlayers or 1) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Sao precisos %d jogadores.", c.minPlayers or 1))
		return true
	end
	local st = blStorage(nome)
	for _, g in ipairs(grupo) do
		local p = g.player
		if not p:getGroup():getAccess() then
			if p:getLevel() < (c.requiredLevel or 0) then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Todos precisam de level %d.", c.requiredLevel))
				return true
			end
			local espera = p:getStorageValue(st) - os.time()
			if espera > 0 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("%s ainda espera %s para enfrentar o %s de novo.", p:getName(), blTexto(espera), nome))
				return true
			end
		end
	end
	if c.specPos then
		for _, p in ipairs(Game.getPlayers()) do
			if blNaArea(c.specPos, p:getPosition()) then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Ja tem um grupo enfrentando o " .. nome .. ".")
				return true
			end
		end
		Position.hasCreatureInArea(c.specPos.from, c.specPos.to, true, false)
	end
	if c.onUseExtra and c.onUseExtra(player, grupo) == false then
		return true
	end
	if c.boss and c.boss.position then
		if not Game.createMonster(nome, c.boss.position, true, true) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "O boss nao conseguiu aparecer. Avise um GM.")
			return true
		end
	end
	for _, m in ipairs(c.monsters or {}) do
		Game.createMonster(m.name, m.pos, true, true)
	end
	-- luta por etapas do Canary (config.encounter): a alavanca comeca o encontro (ele chama os monstros)
	local encontro = c.encounter and Encounter and Encounter.registry[c.encounter]
	if encontro then
		encontro:reset()
		encontro:start()
	end
	local tempo = c.timeToFightAgain or 20 * 3600
	for _, g in ipairs(grupo) do
		g.player:setStorageValue(st, os.time() + tempo)
		if g.destino then
			local destino = Position(g.destino.x, g.destino.y, g.destino.z) -- no Canary pode vir como tabela {x, y, z}
			g.player:teleportTo(destino)
			destino:sendMagicEffect(g.efeito or CONST_ME_TELEPORT)
		end
	end
	if c.specPos and c.exit then
		local area, saida = c.specPos, c.exit
		local nomeEncontro = c.encounter
		addEvent(function()
			for _, p in ipairs(Game.getPlayers()) do
				if blNaArea(area, p:getPosition()) then
					p:teleportTo(saida)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "O tempo acabou.")
				end
			end
			local e = nomeEncontro and Encounter and Encounter.registry[nomeEncontro]
			if e then e:reset() end
		end, (c.timeToDefeat or 30 * 60) * 1000)
	end
	item:transform(item:getId() == 1945 and 1946 or (item:getId() == 1946 and 1945 or item:getId()))
	return true
end

function Position:hasCreature(teleportTo)
	local tile = Tile(self)
	local creature = tile and tile:getTopCreature()
	if creature then
		creature:teleportTo(teleportTo, true)
	end
end

if not Position.isInRange then
	function Position:isInRange(from, to)
		return self.x >= from.x and self.x <= to.x and self.y >= from.y and self.y <= to.y and self.z >= from.z and self.z <= to.z
	end
end

if not Player.getPossessivePronoun then
	function Player:getPossessivePronoun() return self:getSex() == PLAYERSEX_FEMALE and "her" or "his" end
end

-- espera de boss do Canary = a do BossLever (storage 47100 a 47199 pelo nome)
local function storageEsperaBoss(nome)
	local h = 0
	for i = 1, #nome do
		h = (h * 31 + nome:byte(i)) % 100
	end
	return 47100 + h
end
if not Player.canFightBoss then
	function Player:canFightBoss(nome)
		return self:getStorageValue(storageEsperaBoss(nome)) <= os.time()
	end
end
-- setBossCooldown / getBossCooldown do Canary (mesma storage que canFightBoss)
if not Player.setBossCooldown then
	function Player:setBossCooldown(nome, quando)
		self:setStorageValue(storageEsperaBoss(nome), quando)
	end
	function Player:getBossCooldown(nome)
		return math.max(0, self:getStorageValue(storageEsperaBoss(nome)))
	end
end
-- chaves de config do Canary que o nosso config.lua nao tem
if configKeys and not configKeys.BOSS_DEFAULT_TIME_TO_FIGHT_AGAIN then
	configKeys.BOSS_DEFAULT_TIME_TO_FIGHT_AGAIN = "FOLGAOT_BOSS_ESPERA"
	configKeys.RATE_BOSS_HEALTH = "FOLGAOT_BOSS_VIDA"
	local extras = {FOLGAOT_BOSS_ESPERA = 20 * 60 * 60, FOLGAOT_BOSS_VIDA = 1}
	local getNumber, getFloat = configManager.getNumber, configManager.getFloat
	configManager.getNumber = function(k) if extras[k] then return extras[k] end return getNumber(k) end
	configManager.getFloat = function(k) if extras[k] then return extras[k] end return getFloat(k) end
end

if not Monster.setReward then
	function Monster:setReward() return true end -- baus de recompensa de boss do Canary nao existem aqui
end

-- duracao "20h", "1d12h", "30m" (em ms, como no Canary)
if not ParseDuration then
	function ParseDuration(duration)
		if not duration then return nil end
		if type(duration) == "number" then return duration end
		local mult = {w = 7 * 24 * 3600000, d = 24 * 3600000, h = 3600000, m = 60000, s = 1000, ms = 1}
		local total = 0
		for num, unidade in string.gmatch(duration, "([%d%.]+)(%a+)") do
			total = total + (tonumber(num) or 0) * (mult[unidade] or 0)
		end
		return total
	end
end

if not toKey then
	function toKey(str)
		return (str:lower():gsub(" ", "-"):gsub("%s+", ""))
	end
end

if configManager and not configManager.getFloat then
	configManager.getFloat = function(key) return tonumber(configManager.getNumber(key)) or 1 end
end

if not SimpleTeleport then
	-- piso que leva para outro lugar (com condicao opcional), como no Canary
	function SimpleTeleport(from, destination, condition, disableEffect)
		local teleport = MoveEvent()
		function teleport.onStepIn(creature, item, position, fromPosition)
			local player = creature:getPlayer()
			if not player then return false end
			if condition and not condition(player, item, position, fromPosition) then return false end
			player:teleportTo(destination)
			if not disableEffect then player:getPosition():sendMagicEffect(CONST_ME_TELEPORT) end
			return true
		end
		teleport:type("stepin")
		teleport:position(from)
		teleport:register()
		return teleport
	end
end

-- constantes e funcoes do Canary que o TFS 1.5 nao tem (usadas por bosses das quests portadas)
SCHEDULER_MIN_TICKS = SCHEDULER_MIN_TICKS or 50

-- storage em monstro (no Canary toda criatura tem storage; aqui so jogador tem): guardado em memoria pelo id
QC.storageCriatura = QC.storageCriatura or {}
if not Monster.getStorageValue then
	function Monster.getStorageValue(self, chave)
		local t = QC.storageCriatura[self:getId()]
		local v = t and t[chave]
		return v == nil and -1 or v
	end
	function Monster.setStorageValue(self, chave, valor)
		local id = self:getId()
		QC.storageCriatura[id] = QC.storageCriatura[id] or {}
		QC.storageCriatura[id][chave] = valor
		return true
	end
end

-- clearForgotten do Canary (data/libs/functions/functions.lua): tira os jogadores da sala do boss e zera o contador
-- (usado nas Warzones 4 a 6: sem ele o geode ficava cheio e o boss nunca mais podia ser chamado)
if not clearForgotten then
	function clearForgotten(fromPosition, toPosition, exitPosition, storage)
		for x = fromPosition.x, toPosition.x do
			for y = fromPosition.y, toPosition.y do
				for z = fromPosition.z, toPosition.z do
					local tile = Tile(Position(x, y, z))
					local creature = tile and tile:getTopCreature()
					if creature then
						if creature:isPlayer() then
							creature:teleportTo(exitPosition)
							exitPosition:sendMagicEffect(CONST_ME_TELEPORT)
							creature:say("Time out! You were teleported out by strange forces.", TALKTYPE_MONSTER_SAY)
						elseif creature:isMonster() then
							creature:remove()
						end
					end
				end
			end
		end
		Game.setStorageValue(storage, 0)
	end
end

-- clearBossRoom / clearRoom do Canary (data/libs/functions/functions.lua): limpam a sala do boss
if not clearBossRoom then
	function clearBossRoom(playerId, centerPosition, onlyPlayers, rangeX, rangeY, exitPosition)
		for _, c in ipairs(Game.getSpectators(centerPosition, false, onlyPlayers, rangeX, rangeX, rangeY, rangeY)) do
			if c:isPlayer() and (playerId == nil or c:getId() == playerId) then
				c:teleportTo(exitPosition)
				exitPosition:sendMagicEffect(CONST_ME_TELEPORT)
			elseif c:isMonster() then
				c:remove()
			end
		end
	end
end
if not clearRoom then
	function clearRoom(centerPosition, rangeX, rangeY, resetGlobalStorage)
		for _, c in ipairs(Game.getSpectators(centerPosition, false, false, rangeX, rangeX, rangeY, rangeY)) do
			if c:isMonster() then c:remove() end
		end
		if resetGlobalStorage ~= nil and Game.getStorageValue(resetGlobalStorage) == 1 then
			Game.setStorageValue(resetGlobalStorage, -1)
		end
	end
end
