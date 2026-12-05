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

-- registra um evento pelo id do Canary
local function ligar(ev, tipo, kind, ...)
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
QC.aidLivre = 48990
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

-- o GlobalEvent que liga os pontos fica em data/scripts/quests_canary/ligar_pontos.lua
function QC.ligarPontos()
	local ok, faltou, diferentes = 0, {}, {}
	for _, p in ipairs(QC.pendentes) do
		local tile = Tile(p.pos)
		local item = tile and escolherItem(tile, p.esperado, p.tipo)
		-- o item esperado (alavanca, chama...) as vezes esta um piso ao lado no nosso mapa
		if p.esperado > 0 and (not item or item:getId() ~= p.esperado) then
			local achou = nil
			for dx = -1, 1 do
				for dy = -1, 1 do
					local t2 = Tile(Position(p.pos.x + dx, p.pos.y + dy, p.pos.z))
					local it2 = t2 and (t2:getItemById(p.esperado) or (t2:getGround() and t2:getGround():getId() == p.esperado and t2:getGround()))
					if it2 and not achou then
						achou = it2
					end
				end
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
	print(string.format(">> [Quests do Canary] %d pontos de quest ligados%s", ok, #faltou > 0 and (" (sem piso: " .. table.concat(faltou, ", ") .. ")") or ""))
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
