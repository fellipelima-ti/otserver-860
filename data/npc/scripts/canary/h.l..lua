-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "H.L."
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 131,
	lookHead = 31,
	lookBody = 114,
	lookLegs = 19,
	lookFeet = 114,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "trader",
}
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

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

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "ancient shield", clientId = 2532, sell = 49 },
	{ itemName = "axe", clientId = 2386, sell = 6 },
	{ itemName = "barbarian axe", clientId = 2429, sell = 30 },
	{ itemName = "battle axe", clientId = 2378, sell = 40 },
	{ itemName = "battle hammer", clientId = 2417, sell = 40 },
	{ itemName = "battle shield", clientId = 2513, sell = 50 },
	{ itemName = "black shield", clientId = 2529, sell = 5 },
	{ itemName = "blessed shield", clientId = 2523, sell = 650 },
	{ itemName = "bonelord shield", clientId = 2518, sell = 79 },
	{ itemName = "bow", clientId = 2456, sell = 15 },
	{ itemName = "brass armor", clientId = 2465, sell = 50 },
	{ itemName = "brass helmet", clientId = 2460, sell = 8 },
	{ itemName = "brass legs", clientId = 2478, sell = 15 },
	{ itemName = "brass shield", clientId = 2511, sell = 15 },
	{ itemName = "bright sword", clientId = 2407, sell = 280 },
	{ itemName = "broadsword", clientId = 2413, sell = 10 },
	{ itemName = "carlin sword", clientId = 2395, sell = 5 },
	{ itemName = "chain armor", clientId = 2464, sell = 30 },
	{ itemName = "chain helmet", clientId = 2458, sell = 4 },
	{ itemName = "clerical mace", clientId = 2423, sell = 30 },
	{ itemName = "club", clientId = 2382, sell = 1 },
	{ itemName = "combat knife", clientId = 2404, sell = 1 },
	{ itemName = "copper shield", clientId = 2530, sell = 10 },
	{ itemName = "crossbow", clientId = 2455, sell = 20 },
	{ itemName = "crowbar", clientId = 2416, sell = 1 },
	{ itemName = "crown armor", clientId = 2487, sell = 210 },
	{ itemName = "crown helmet", clientId = 2491, sell = 70 },
	{ itemName = "crown legs", clientId = 2488, sell = 60 },
	{ itemName = "crown shield", clientId = 2519, sell = 109 },
	{ itemName = "dagger", clientId = 2379, sell = 1 },
	{ itemName = "dark armor", clientId = 2489, sell = 130 },
	{ itemName = "dark helmet", clientId = 2490, sell = 40 },
	{ itemName = "dark shield", clientId = 2521, sell = 60 },
	{ itemName = "demon armor", clientId = 2494, sell = 195 },
	{ itemName = "demon helmet", clientId = 2493, sell = 95 },
	{ itemName = "demon legs", clientId = 2495, sell = 84 },
	{ itemName = "demon shield", clientId = 2520, sell = 130 },
	{ itemName = "devil helmet", clientId = 2462, sell = 80 },
	{ itemName = "double axe", clientId = 2387, sell = 70 },
	{ itemName = "doublet", clientId = 2485, sell = 1 },
	{ itemName = "dragon lance", clientId = 2314, sell = 90 },
	{ itemName = "dragon scale legs", clientId = 2469, sell = 180 },
	{ itemName = "dragon scale mail", clientId = 2492, sell = 280 },
	{ itemName = "dragon shield", clientId = 2516, sell = 115 },
	{ itemName = "dwarven shield", clientId = 2525, sell = 55 },
	{ itemName = "fire axe", clientId = 2432, sell = 280 },
	{ itemName = "fire sword", clientId = 2392, sell = 335 },
	{ itemName = "giant sword", clientId = 2393, sell = 100 },
	{ itemName = "golden armor", clientId = 2466, sell = 580 },
	{ itemName = "golden helmet", clientId = 2471, sell = 420 },
	{ itemName = "golden legs", clientId = 2470, sell = 120 },
	{ itemName = "golden sickle", clientId = 2418, sell = 10 },
	{ itemName = "great axe", clientId = 2415, sell = 300 },
	{ itemName = "great shield", clientId = 2522, sell = 480 },
	{ itemName = "griffin shield", clientId = 2533, sell = 59 },
	{ itemName = "guardian halberd", clientId = 2427, sell = 120 },
	{ itemName = "guardian shield", clientId = 2515, sell = 150 },
	{ itemName = "halberd", clientId = 2381, sell = 50 },
	{ itemName = "hand axe", clientId = 2380, sell = 5 },
	{ itemName = "hatchet", clientId = 2388, sell = 7 },
	{ itemName = "horned helmet", clientId = 2496, sell = 155 },
	{ itemName = "ice rapier", clientId = 2396, sell = 250 },
	{ itemName = "iron hammer", clientId = 2422, sell = 9 },
	{ itemName = "iron helmet", clientId = 2459, sell = 30 },
	{ itemName = "katana", clientId = 2412, sell = 8 },
	{ itemName = "knife", clientId = 2403, sell = 1 },
	{ itemName = "knight armor", clientId = 2476, sell = 140 },
	{ itemName = "knight axe", clientId = 2430, sell = 50 },
	{ itemName = "knight legs", clientId = 2477, sell = 130 },
	{ itemName = "leather armor", clientId = 2467, sell = 2 },
	{ itemName = "leather helmet", clientId = 2461, sell = 1 },
	{ itemName = "legion helmet", clientId = 2480, sell = 8 },
	{ itemName = "longsword", clientId = 2397, sell = 8 },
	{ itemName = "mace", clientId = 2398, sell = 8 },
	{ itemName = "machete", clientId = 2420, sell = 6 },
	{ itemName = "magic longsword", clientId = 2390, sell = 460 },
	{ itemName = "magic plate armor", clientId = 2472, sell = 720 },
	{ itemName = "magic sword", clientId = 2400, sell = 350 },
	{ itemName = "mastermind shield", clientId = 2514, sell = 550 },
	{ itemName = "morning star", clientId = 2394, sell = 50 },
	{ itemName = "naginata", clientId = 2426, sell = 80 },
	{ itemName = "noble armor", clientId = 2486, sell = 140 },
	{ itemName = "obsidian lance", clientId = 2425, sell = 50 },
	{ itemName = "orcish axe", clientId = 2428, sell = 12 },
	{ itemName = "ornamented shield", clientId = 2524, sell = 45 },
	{ itemName = "plate armor", clientId = 2463, sell = 110 },
	{ itemName = "plate shield", clientId = 2510, sell = 25 },
	{ itemName = "poison dagger", clientId = 2411, sell = 5 },
	{ itemName = "rapier", clientId = 2384, sell = 5 },
	{ itemName = "rose shield", clientId = 2527, sell = 49 },
	{ itemName = "sabre", clientId = 2385, sell = 6 },
	{ itemName = "scale armor", clientId = 2483, sell = 75 },
	{ itemName = "scimitar", clientId = 2419, sell = 10 },
	{ itemName = "serpent sword", clientId = 2409, sell = 15 },
	{ itemName = "shield of honour", clientId = 2517, sell = 520 },
	{ itemName = "short sword", clientId = 2406, sell = 3 },
	{ itemName = "sickle", clientId = 2405, sell = 1 },
	{ itemName = "silver mace", clientId = 2424, sell = 270 },
	{ itemName = "soldier helmet", clientId = 2481, sell = 16 },
	{ itemName = "spear", clientId = 2389, sell = 2 },
	{ itemName = "spike sword", clientId = 2383, sell = 25 },
	{ itemName = "staff", clientId = 2401, sell = 1 },
	{ itemName = "steel helmet", clientId = 2457, sell = 60 },
	{ itemName = "steel shield", clientId = 2509, sell = 30 },
	{ itemName = "stonecutter axe", clientId = 2431, sell = 320 },
	{ itemName = "strange helmet", clientId = 2479, sell = 55 },
	{ itemName = "studded armor", clientId = 2484, sell = 18 },
	{ itemName = "studded helmet", clientId = 2482, sell = 2 },
	{ itemName = "studded legs", clientId = 2468, sell = 15 },
	{ itemName = "studded shield", clientId = 2526, sell = 2 },
	{ itemName = "sword", clientId = 2376, sell = 7 },
	{ itemName = "throwing knife", clientId = 2410, sell = 2 },
	{ itemName = "throwing star", clientId = 2399, sell = 2 },
	{ itemName = "thunder hammer", clientId = 2421, sell = 450 },
	{ itemName = "tower shield", clientId = 2528, sell = 90 },
	{ itemName = "two handed sword", clientId = 2377, sell = 60 },
	{ itemName = "vampire shield", clientId = 2534, sell = 119 },
	{ itemName = "viking helmet", clientId = 2473, sell = 12 },
	{ itemName = "viking shield", clientId = 2531, sell = 35 },
	{ itemName = "war hammer", clientId = 2391, sell = 90 },
	{ itemName = "warlord sword", clientId = 2408, sell = 360 },
	{ itemName = "warrior helmet", clientId = 2475, sell = 75 },
	{ itemName = "winged helmet", clientId = 2474, sell = 320 },
	{ itemName = "wooden shield", clientId = 2512, sell = 1 },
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
if not ok then print("[NPC Canary] H.L.: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
