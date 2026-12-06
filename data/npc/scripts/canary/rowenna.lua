-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Rowenna"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 139,
	lookHead = 115,
	lookBody = 38,
	lookLegs = 76,
	lookFeet = 38,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "trader",
}
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Selling and buying fine weapons!" },
}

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

npcHandler:setMessage(MESSAGE_GREET, "Welcome to the finest weaponshop in the land, |PLAYERNAME|! Tell me if you're looking for a good {trade}.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Good bye. Come back soon.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good bye. Come back soon.")
npcHandler:setMessage(MESSAGE_SENDTRADE, "Of course, just browse through my wares.")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "axe", clientId = 2386, buy = 20, sell = 7 },
	{ itemName = "battle axe", clientId = 2378, buy = 235, sell = 80 },
	{ itemName = "battle hammer", clientId = 2417, buy = 350, sell = 120 },
	{ itemName = "bone club", clientId = 2449, sell = 5 },
	{ itemName = "bone sword", clientId = 2450, buy = 75, sell = 20 },
	{ itemName = "carlin sword", clientId = 2395, buy = 473, sell = 118 },
	{ itemName = "club", clientId = 2382, buy = 5, sell = 1 },
	{ itemName = "crowbar", clientId = 2416, buy = 260, sell = 50 },
	{ itemName = "dagger", clientId = 2379, buy = 5, sell = 2 },
	{ itemName = "double axe", clientId = 2387, sell = 260 },
	{ itemName = "durable exercise axe", clientId = 55280, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise bow", clientId = 55282, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise club", clientId = 55281, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise shield", clientId = 44066, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise sword", clientId = 55279, buy = 1250000, count = 1800 },
	{ itemName = "exercise axe", clientId = 48553, buy = 347222, count = 500 },
	{ itemName = "exercise bow", clientId = 48555, buy = 347222, count = 500 },
	{ itemName = "exercise club", clientId = 48554, buy = 347222, count = 500 },
	{ itemName = "exercise shield", clientId = 44065, buy = 347222, count = 500 },
	{ itemName = "exercise sword", clientId = 48552, buy = 347222, count = 500 },
	{ itemName = "fire sword", clientId = 2392, sell = 1000 },
	{ itemName = "halberd", clientId = 2381, sell = 400 },
	{ itemName = "hand axe", clientId = 2380, buy = 8, sell = 4 },
	{ itemName = "hatchet", clientId = 2388, sell = 25 },
	{ itemName = "katana", clientId = 2412, sell = 35 },
	{ itemName = "lasting exercise axe", clientId = 55286, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise bow", clientId = 55288, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise club", clientId = 55287, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise shield", clientId = 44067, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise sword", clientId = 55285, buy = 10000000, count = 14400 },
	{ itemName = "longsword", clientId = 2397, buy = 160, sell = 51 },
	{ itemName = "mace", clientId = 2398, buy = 90, sell = 30 },
	{ itemName = "morning star", clientId = 2394, buy = 430, sell = 100 },
	{ itemName = "orcish axe", clientId = 2428, sell = 350 },
	{ itemName = "rapier", clientId = 2384, buy = 15, sell = 5 },
	{ itemName = "sabre", clientId = 2385, buy = 35 },
	{ itemName = "short sword", clientId = 2406, buy = 26 },
	{ itemName = "sickle", clientId = 2405, buy = 7 },
	{ itemName = "spike sword", clientId = 2383, buy = 8000 },
	{ itemName = "sword", clientId = 2376, buy = 85 },
	{ itemName = "throwing knife", clientId = 2410, buy = 25 },
	{ itemName = "two handed sword", clientId = 2377, buy = 950 },
	{ itemName = "war hammer", clientId = 2391, buy = 10000 },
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
if not ok then print("[NPC Canary] Rowenna: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
