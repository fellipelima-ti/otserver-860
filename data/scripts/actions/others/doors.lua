local positionOffsets = {
	Position(1, 0, 0), -- east
	Position(0, 1, 0), -- south
	Position(-1, 0, 0), -- west
	Position(0, -1, 0) -- north
}

--[[
When closing a door with a creature in it findPushPosition will find the most appropriate
adjacent position following a prioritization order.
The function returns the position of the first tile that fulfills all the checks in a round.
The function loops trough east -> south -> west -> north on each following line in that order.
In round 1 it checks if there's an unhindered walkable tile without any creature.
In round 2 it checks if there's a tile with a creature.
In round 3 it checks if there's a tile blocked by a movable tile-blocking item.
In round 4 it checks if there's a tile blocked by a magic wall or wild growth.
]]
local function findPushPosition(creature, round)
	local pos = creature:getPosition()
	for _, offset in ipairs(positionOffsets) do
		local offsetPosition = pos + offset
		local tile = Tile(offsetPosition)
		if tile then
			local creatureCount = tile:getCreatureCount()
			if round == 1 then
				if tile:queryAdd(creature) == RETURNVALUE_NOERROR and creatureCount == 0 then
					if not tile:hasFlag(TILESTATE_PROTECTIONZONE) or (tile:hasFlag(TILESTATE_PROTECTIONZONE) and creature:canAccessPz()) then
						return offsetPosition
					end
				end
			elseif round == 2 then
				if creatureCount > 0 then
					if not tile:hasFlag(TILESTATE_PROTECTIONZONE) or (tile:hasFlag(TILESTATE_PROTECTIONZONE) and creature:canAccessPz()) then
						return offsetPosition
					end
				end
			elseif round == 3 then
				local topItem = tile:getTopDownItem()
				if topItem then
					if topItem:getType():isMovable() then
						return offsetPosition
					end
				end
			else
				if tile:getItemById(ITEM_MAGICWALL) or tile:getItemById(ITEM_WILDGROWTH) then
					return offsetPosition
				end
			end
		end
	end
	if round < 4 then
		return findPushPosition(creature, round + 1)
	end
end

local door = Action()

-- FolgaOt: portas do Tibia atual (mapa do Canary), com os pares fechada/aberta de data/lib/core/helblazer_portas_canary.lua
local PC = PORTAS_CANARY or {abrir = {}, fechar = {}, trancada = {}, trancar = {}, quest = {}, questAberta = {}, nivel = {}, nivelAberta = {}}

local function empurrarECriaturas(toPosition, player)
	local lista = {}
	local doorCreatures = Tile(toPosition):getCreatures()
	if doorCreatures and #doorCreatures > 0 then
		for _, doorCreature in pairs(doorCreatures) do
			local pushPosition = findPushPosition(doorCreature, 1)
			if not pushPosition then
				player:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
				return false
			end
			table.insert(lista, {creature = doorCreature, position = pushPosition})
		end
		for _, t in ipairs(lista) do
			t.creature:teleportTo(t.position, true)
		end
	end
	return true
end

local function portaCanary(player, item, itemId, toPosition)
	if PC.quest[itemId] then
		local p = item:getPosition()
		if item.actionid == 0 or p.x >= 30000 or player:getStorageValue(item.actionid) ~= -1 or player:getGroup():getAccess() then
			item:transform(PC.quest[itemId])
			player:teleportTo(toPosition, true)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The door seems to be sealed against unwanted intruders.")
		end
		return true
	elseif PC.nivel[itemId] then
		if item.actionid == 0 or player:getLevel() >= item.actionid - actionIds.levelDoor or player:getGroup():getAccess() then
			item:transform(PC.nivel[itemId])
			player:teleportTo(toPosition, true)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Only the worthy may pass.")
		end
		return true
	elseif PC.trancada[itemId] then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "It is locked.")
		return true
	elseif PC.fechar[itemId] or PC.questAberta[itemId] or PC.nivelAberta[itemId] then
		if empurrarECriaturas(toPosition, player) then
			item:transform(PC.fechar[itemId] or PC.questAberta[itemId] or PC.nivelAberta[itemId])
		end
		return true
	elseif PC.abrir[itemId] then
		item:transform(PC.abrir[itemId])
		return true
	end
	return nil
end

function door.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if folgaotTentarAcaoQuest(player, item, fromPosition, target, toPosition, isHotkey) then
		return true
	end
	local itemId = item:getId()
	local canary = portaCanary(player, item, itemId, toPosition)
	if canary ~= nil then
		return canary
	end
	if table.contains(closedQuestDoors, itemId) then
		-- FolgaOt: no Tibia atual (mapa do Canary) as portas de quest nao tem action id no mapa
		-- (o Canary poe por script); la elas abrem para todos (os baus ja contam uma vez por personagem)
		local p = item:getPosition()
		if item.actionid == 0 or p.x >= 30000 or player:getStorageValue(item.actionid) ~= -1 or player:getGroup():getAccess() then
			item:transform(itemId + 1)
			player:teleportTo(toPosition, true)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The door seems to be sealed against unwanted intruders.")
		end
		return true
	elseif table.contains(closedLevelDoors, itemId) then
		-- FolgaOt: porta de level sem action id (mapa do Canary) abre para todos
		if item.actionid == 0 or player:getLevel() >= item.actionid - actionIds.levelDoor or player:getGroup():getAccess() then
			item:transform(itemId + 1)
			player:teleportTo(toPosition, true)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Only the worthy may pass.")
		end
		return true
	elseif table.contains(keys, itemId) then
		local tile = Tile(toPosition)
		if not tile then
			return false
		end
		target = tile:getTopVisibleThing()
		if target.actionid == 0 then
			return false
		end
		if table.contains(keys, target.itemid) then
			return false
		end
		-- chave em porta do Tibia atual: trancada -> fechada; fechada ou aberta -> trancada
		local alvo = target.itemid
		if PC.trancada[alvo] or PC.trancar[alvo] or (PC.fechar[alvo] and PC.trancar[PC.fechar[alvo]]) then
			if item.actionid ~= target.actionid then
				player:sendTextMessage(MESSAGE_STATUS_SMALL, "The key does not match.")
				return true
			end
			if PC.trancada[alvo] then
				target:transform(PC.trancada[alvo])
			elseif PC.trancar[alvo] then
				target:transform(PC.trancar[alvo])
			else
				target:transform(PC.trancar[PC.fechar[alvo]])
			end
			return true
		end
		if not table.contains(openDoors, target.itemid) and not table.contains(closedDoors, target.itemid) and not table.contains(lockedDoors, target.itemid) then
			return false
		end
		if item.actionid ~= target.actionid then
			player:sendTextMessage(MESSAGE_STATUS_SMALL, "The key does not match.")
			return true
		end
		local transformTo = target.itemid + 2
		if table.contains(openDoors, target.itemid) then
			transformTo = target.itemid - 2
		elseif table.contains(closedDoors, target.itemid) then
			transformTo = target.itemid - 1
		end
		target:transform(transformTo)
		return true
	elseif table.contains(lockedDoors, itemId) then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "It is locked.")
		return true	
	elseif table.contains(openDoors, itemId) or table.contains(openExtraDoors, itemId) or table.contains(openHouseDoors, itemId) then
		local creaturePositionTable = {}
		local doorCreatures = Tile(toPosition):getCreatures()
		if doorCreatures and #doorCreatures > 0 then
			for _, doorCreature in pairs(doorCreatures) do
				local pushPosition = findPushPosition(doorCreature, 1)
				if not pushPosition then
					player:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
					return true
				end
				table.insert(creaturePositionTable, {creature = doorCreature, position = pushPosition})
			end
			for _, tableCreature in ipairs(creaturePositionTable) do
				tableCreature.creature:teleportTo(tableCreature.position, true)
			end
		end
	
		item:transform(itemId - 1)
		return true	
	elseif table.contains(closedDoors, itemId) or table.contains(closedExtraDoors, itemId) or table.contains(closedHouseDoors, itemId) then
		item:transform(itemId + 1)
		return true
	end
	return false
end

local doorTables = {keys, openDoors, closedDoors, lockedDoors, openExtraDoors, closedExtraDoors, openHouseDoors, closedHouseDoors, closedQuestDoors, closedLevelDoors}
local registrados = {}
for _, doors in pairs(doorTables) do
	for _, doorId in pairs(doors) do
		if not registrados[doorId] then
			registrados[doorId] = true
			door:id(doorId)
		end
	end
end
for _, mapa in pairs(PC) do
	for doorId in pairs(mapa) do
		if not registrados[doorId] then
			registrados[doorId] = true
			door:id(doorId)
		end
	end
end
door:register()
