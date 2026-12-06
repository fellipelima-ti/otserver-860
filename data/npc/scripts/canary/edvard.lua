-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Edvard"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 128,
	lookHead = 59,
	lookBody = 115,
	lookLegs = 96,
	lookFeet = 95,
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
	{ text = "Have you moved to a new home? I'm the specialist for equipping it." },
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

keywordHandler:addKeyword({ "furniture" }, StdModule.say, { npcHandler = npcHandler, text = "Well, as you can see, I sell furniture. Ask me for a {trade} if you're interested to see my wares." })

npcHandler:setMessage(MESSAGE_GREET, "Welcome to Edron Furniture Store, |PLAYERNAME|.")
npcHandler:setMessage(MESSAGE_SENDTRADE, "Have a look. Most furniture comes in handy kits. Just use them in your house to assemble the furniture. Do you want to see only a certain {type} of furniture?")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "amphora", clientId = 2023, buy = 4 },
	{ itemName = "armor rack kit", clientId = 6111, buy = 90 },
	{ itemName = "barrel kit", clientId = 1774, buy = 12 },
	{ itemName = "big table kit", clientId = 1614, buy = 30 },
	{ itemName = "birdcage kit", clientId = 2095, buy = 50 },
	{ itemName = "blue footboard", clientId = 52482, buy = 40 },
	{ itemName = "blue headboard", clientId = 52473, buy = 40 },
	{ itemName = "blue pillow", clientId = 1686, buy = 25 },
	{ itemName = "blue tapestry", clientId = 1872, buy = 25 },
	{ itemName = "bookcase kit", clientId = 6371, buy = 70 },
	{ itemName = "box", clientId = 1738, buy = 10 },
	{ itemName = "canopy footboard", clientId = 52490, buy = 40 },
	{ itemName = "canopy headboard", clientId = 52481, buy = 40 },
	{ itemName = "chest", clientId = 1740, buy = 10 },
	{ itemName = "chimney kit", clientId = 8688, buy = 200 },
	{ itemName = "coal basin kit", clientId = 2604, buy = 25 },
	{ itemName = "cot footboard", clientId = 52486, buy = 40 },
	{ itemName = "cot headboard", clientId = 52477, buy = 40 },
	{ itemName = "crate", clientId = 1739, buy = 10 },
	{ itemName = "cuckoo clock", clientId = 1877, buy = 40 },
	{ itemName = "drawer kit", clientId = 1716, buy = 18 },
	{ itemName = "dresser kit", clientId = 1724, buy = 25 },
	{ itemName = "empty goldfish bowl", clientId = 5928, buy = 50 },
	{ itemName = "flower bowl", clientId = 2102, buy = 6 },
	{ itemName = "globe kit", clientId = 2098, buy = 50 },
	{ itemName = "goblin statue kit", clientId = 1447, buy = 50 },
	{ itemName = "god flowers", clientId = 2100, buy = 5 },
	{ itemName = "green cushioned chair kit", clientId = 1670, buy = 40 },
	{ itemName = "green footboard", clientId = 52483, buy = 40 },
	{ itemName = "green headboard", clientId = 52474, buy = 40 },
	{ itemName = "green pillow", clientId = 1688, buy = 25 },
	{ itemName = "green tapestry", clientId = 1860, buy = 25 },
	{ itemName = "hammock foot section", clientId = 52487, buy = 40 },
	{ itemName = "hammock head section", clientId = 52478, buy = 40 },
	{ itemName = "harp kit", clientId = 2084, buy = 50 },
	{ itemName = "heart pillow", clientId = 1685, buy = 30 },
	{ itemName = "honey flower", clientId = 2103, buy = 5 },
	{ itemName = "indoor plant kit", clientId = 2101, buy = 8 },
	{ itemName = "knight statue kit", clientId = 1442, buy = 50 },
	{ itemName = "large amphora kit", clientId = 2034, buy = 50 },
	{ itemName = "locker kit", clientId = 1732, buy = 30 },
	{ itemName = "minotaur statue kit", clientId = 1446, buy = 50 },
	{ itemName = "orange tapestry", clientId = 1866, buy = 25 },
	{ itemName = "oven kit", clientId = 6356, buy = 80 },
	{ itemName = "pendulum clock kit", clientId = 1728, buy = 75 },
	{ itemName = "piano kit", clientId = 2080, buy = 200 },
	{ itemName = "picture", clientId = 1852, buy = 50 },
	{ itemName = "picture", clientId = 1853, buy = 50 },
	{ itemName = "picture", clientId = 1854, buy = 50 },
	{ itemName = "potted flower", clientId = 2104, buy = 5 },
	{ itemName = "purple tapestry", clientId = 1857, buy = 25 },
	{ itemName = "red cushioned chair kit", clientId = 1666, buy = 40 },
	{ itemName = "red footboard", clientId = 52484, buy = 40 },
	{ itemName = "red headboard", clientId = 52475, buy = 40 },
	{ itemName = "red pillow", clientId = 1687, buy = 25 },
	{ itemName = "red tapestry", clientId = 1869, buy = 25 },
	{ itemName = "rocking chair kit", clientId = 1674, buy = 25 },
	{ itemName = "rocking horse kit", clientId = 2117, buy = 30 },
	{ itemName = "round blue pillow", clientId = 1690, buy = 25 },
	{ itemName = "round purple pillow", clientId = 1692, buy = 25 },
	{ itemName = "round red pillow", clientId = 1691, buy = 25 },
	{ itemName = "round table kit", clientId = 1616, buy = 25 },
	{ itemName = "round turquoise pillow", clientId = 1693, buy = 25 },
	{ itemName = "simple footboard", clientId = 52488, buy = 40 },
	{ itemName = "simple headboard", clientId = 52479, buy = 40 },
	{ itemName = "small blue pillow", clientId = 1681, buy = 20 },
	{ itemName = "small green pillow", clientId = 1679, buy = 20 },
	{ itemName = "small orange pillow", clientId = 1682, buy = 20 },
	{ itemName = "small purple pillow", clientId = 1678, buy = 20 },
	{ itemName = "small red pillow", clientId = 1680, buy = 20 },
	{ itemName = "small table kit", clientId = 1619, buy = 20 },
	{ itemName = "small turquoise pillow", clientId = 1683, buy = 20 },
	{ itemName = "small white pillow", clientId = 1684, buy = 20 },
	{ itemName = "sofa chair kit", clientId = 1658, buy = 55 },
	{ itemName = "square table kit", clientId = 1615, buy = 25 },
	{ itemName = "straw mat foot section", clientId = 52489, buy = 40 },
	{ itemName = "straw mat head section", clientId = 52480, buy = 40 },
	{ itemName = "table lamp kit", clientId = 2064, buy = 35 },
	{ itemName = "telescope kit", clientId = 2582, buy = 70 },
	{ itemName = "treasure chest", clientId = 1746, buy = 1000 },
	{ itemName = "trophy stand", clientId = 7936, buy = 50 },
	{ itemName = "trough kit", clientId = 1775, buy = 7 },
	{ itemName = "trunk kit", clientId = 1750, buy = 10 },
	{ itemName = "vase", clientId = 2008, buy = 3 },
	{ itemName = "venorean cabinet kit", clientId = 38015, buy = 90 },
	{ itemName = "venorean drawer kit", clientId = 38019, buy = 40 },
	{ itemName = "venorean wardrobe kit", clientId = 38017, buy = 50 },
	{ itemName = "wall mirror", clientId = 1851, buy = 40 },
	{ itemName = "water pipe", clientId = 2099, buy = 40 },
	{ itemName = "weapon rack kit", clientId = 6109, buy = 90 },
	{ itemName = "white tapestry", clientId = 1880, buy = 25 },
	{ itemName = "wooden chair kit", clientId = 1652, buy = 15 },
	{ itemName = "yellow footboard", clientId = 52485, buy = 40 },
	{ itemName = "yellow headboard", clientId = 52476, buy = 40 },
	{ itemName = "yellow pillow", clientId = 1689, buy = 25 },
	{ itemName = "yellow tapestry", clientId = 1863, buy = 25 },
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
if not ok then print("[NPC Canary] Edvard: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
