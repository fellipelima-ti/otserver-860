-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Gladys"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 148,
	lookHead = 57,
	lookBody = 94,
	lookLegs = 78,
	lookFeet = 114,
	lookAddons = 1,
}

npcConfig.flags = {
	floorchange = false,
	profession = "trader",
}
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "badger boots", clientId = 42086, sell = 7500 },
	{ itemName = "basket", clientId = 1989, buy = 6 },
	{ itemName = "bottle", clientId = 11397, buy = 3 },
	{ itemName = "bucket", clientId = 2005, buy = 4 },
	{ itemName = "candelabrum", clientId = 2041, buy = 8 },
	{ itemName = "candlestick", clientId = 2047, buy = 2 },
	{ itemName = "closed trap", clientId = 2578, buy = 280, sell = 75 },
	{ itemName = "crowbar", clientId = 2416, buy = 260, sell = 50 },
	{ itemName = "crusher", clientId = 46627, buy = 500 },
	{ itemName = "fishing rod", clientId = 2580, buy = 150, sell = 40 },
	{ itemName = "fox paw", clientId = 47462, sell = 100 },
	{ itemName = "fur armor", clientId = 42085, sell = 5000 },
	{ itemName = "hand auger", clientId = 51334, buy = 25 },
	{ itemName = "machete", clientId = 2420, buy = 35, sell = 6 },
	{ itemName = "net", clientId = 51489, buy = 50 },
	{ itemName = "pick", clientId = 2553, buy = 50, sell = 15 },
	{ itemName = "present", clientId = 1990, buy = 10 },
	{ itemName = "rope", clientId = 2120, buy = 50, sell = 15 },
	{ itemName = "scythe", clientId = 2550, buy = 50, sell = 10 },
	{ itemName = "shovel", clientId = 2554, buy = 50, sell = 8 },
	{ itemName = "torch", clientId = 2050, buy = 2 },
	{ itemName = "watch", clientId = 6091, buy = 20, sell = 6 },
	{ itemName = "werebadger claws", clientId = 42051, sell = 160 },
	{ itemName = "werebadger skull", clientId = 42055, sell = 185 },
	{ itemName = "werebear fur", clientId = 42057, sell = 185 },
	{ itemName = "werebear skull", clientId = 42057, sell = 195 },
	{ itemName = "wereboar hooves", clientId = 42053, sell = 175 },
	{ itemName = "wereboar loincloth", clientId = 42087, sell = 1500 },
	{ itemName = "wereboar tusk", clientId = 42054, sell = 165 },
	{ itemName = "werefox tail", clientId = 47463, sell = 200 },
	{ itemName = "werewolf amulet", clientId = 42060, sell = 3000 },
	{ itemName = "werewolf fang", clientId = 42052, sell = 180 },
	{ itemName = "werewolf fur", clientId = 11234, sell = 380 },
	{ itemName = "wooden hammer", clientId = 2556, sell = 15 },
	{ itemName = "worm", clientId = 3976, buy = 1 },
}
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

npcType:register(npcConfig)

end
setfenv(corpo, ambiente)
local ok, erro = pcall(corpo)
if not ok then print("[NPC Canary] Gladys: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
