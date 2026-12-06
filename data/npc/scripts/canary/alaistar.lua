-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Alaistar"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 133,
	lookHead = 19,
	lookBody = 76,
	lookLegs = 60,
	lookFeet = 1,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "trader",
}
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

local itemsTable = {
	["potions"] = {
		{ itemName = "empty potion flask", clientId = 7634, sell = 5 },
		{ itemName = "empty potion flask", clientId = 7635, sell = 5 },
		{ itemName = "empty potion flask", clientId = 7636, sell = 5 },
		{ itemName = "great health potion", clientId = 7591, buy = 225 },
		{ itemName = "great mana potion", clientId = 7590, buy = 158 },
		{ itemName = "great spirit potion", clientId = 8472, buy = 254 },
		{ itemName = "health potion", clientId = 7618, buy = 50 },
		{ itemName = "mana potion", clientId = 7620, buy = 56 },
		{ itemName = "strong health potion", clientId = 7588, buy = 115 },
		{ itemName = "strong mana potion", clientId = 7589, buy = 108 },
		{ itemName = "supreme health potion", clientId = 43375, buy = 650 },
		{ itemName = "ultimate health potion", clientId = 8473, buy = 379 },
		{ itemName = "ultimate mana potion", clientId = 43373, buy = 488 },
		{ itemName = "ultimate spirit potion", clientId = 43374, buy = 488 },
		{ itemName = "vial", clientId = 11396, sell = 5 },
	},
	["creature products"] = {
		{ itemName = "cowbell", clientId = 41204, sell = 210 },
		{ itemName = "execowtioner mask", clientId = 41201, sell = 240 },
		{ itemName = "giant pacifier", clientId = 41199, sell = 170 },
		{ itemName = "glob of glooth", clientId = 41182, sell = 125 },
		{ itemName = "glooth injection tube", clientId = 41103, sell = 350 },
		{ itemName = "metal jaw", clientId = 41193, sell = 260 },
		{ itemName = "metal toe", clientId = 41198, sell = 430 },
		{ itemName = "mooh'tah shell", clientId = 41202, sell = 110 },
		{ itemName = "moohtant horn", clientId = 41200, sell = 140 },
		{ itemName = "necromantic rust", clientId = 41196, sell = 390 },
		{ itemName = "poisoned fang", clientId = 41195, sell = 130 },
		{ itemName = "seacrest hair", clientId = 41801, sell = 260 },
		{ itemName = "seacrest pearl", clientId = 41747, sell = 400 },
		{ itemName = "seacrest scale", clientId = 41800, sell = 150 },
		{ itemName = "slime heart", clientId = 41194, sell = 160 },
		{ itemName = "slimy leaf tentacle", clientId = 41197, sell = 320 },
	},
}

npcConfig.shop = {}
for _, categoryTable in pairs(itemsTable) do
	for _, itemTable in ipairs(categoryTable) do
		table.insert(npcConfig.shop, itemTable)
	end
end

-- On buy npc shop message
npcType.onBuyItem = function(npc, player, itemId, subType, amount, ignore, inBackpacks, totalCost)
	npc:sellItem(player, itemId, amount, subType, 0, ignore, inBackpacks)
end
-- On sell npc shop message
npcType.onSellItem = function(npc, player, itemId, subtype, amount, ignore, name, totalCost)
	player:sendTextMessage(MESSAGE_TRADE, string.format("Sold %ix %s for %i gold.", amount, name, totalCost))
end
-- On check npc shop message (look item)
npcType.onCheckItem = function(npc, player, clientId, subType) end

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local categoryTable = itemsTable[message:lower()]

	if categoryTable then
		local remainingCategories = npc:getRemainingShopCategories(message:lower(), itemsTable)
		npcHandler:say("Of course, just browse through my wares. You can also look at " .. remainingCategories .. ".", npc, player)
		npc:openShopWindowTable(player, categoryTable)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)

end
setfenv(corpo, ambiente)
local ok, erro = pcall(corpo)
if not ok then print("[NPC Canary] Alaistar: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
