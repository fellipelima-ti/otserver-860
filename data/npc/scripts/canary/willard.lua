-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Willard"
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
	lookHead = 58,
	lookBody = 104,
	lookLegs = 0,
	lookFeet = 116,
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
	{ text = "Selling weapons, ammunition and armor. Special offers only available here, have a look!" },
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

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	if MsgContains(message, "package for rashid") then
		if player:getStorageValue(52558) >= 1 and player:getStorageValue(52558) < 3 then
			npcHandler:say({
				"Oooh, damn, I completely forgot about that. I was supposed to pick it up from the Outlaw Camp. ...",
				"I can't leave my shop here right now, please go and talk to Snake Eye about that package... I promise he won't make any trouble. ...",
				"Don't tell Rashid! I really don't want him to know that I forgot his order. Okay?",
			}, npc, creature)
			npcHandler:setTopic(playerId, 1)
		end
	elseif MsgContains(message, "yes") then
		if npcHandler:getTopic(playerId) == 1 then
			npcHandler:say("Thank you, I appreciate it. Don't forget to mention the package to Snake.", npc, creature)
			player:setStorageValue(52558, player:getStorageValue(52558) + 1)
			npcHandler:setTopic(playerId, 0)
		end
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Greetings and Banor be with you, |PLAYERNAME|! May I interest you in a {trade} for weapons, ammunition or armor?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Farewell, |PLAYERNAME|.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Farewell, |PLAYERNAME|.")
npcHandler:setMessage(MESSAGE_SENDTRADE, "Of course, just browse through my wares. If you're only interested in {distance} equipment, let me know.")

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "arrow", clientId = 2544, buy = 3 },
	{ itemName = "axe", clientId = 2386, buy = 20, sell = 7 },
	{ itemName = "barbarian axe", clientId = 2429, buy = 590, sell = 185 },
	{ itemName = "battle axe", clientId = 2378, buy = 235, sell = 80 },
	{ itemName = "battle hammer", clientId = 2417, buy = 350, sell = 120 },
	{ itemName = "battle shield", clientId = 2513, sell = 95 },
	{ itemName = "blue quiver", clientId = 55848, buy = 400 },
	{ itemName = "bolt", clientId = 2543, buy = 4 },
	{ itemName = "bone club", clientId = 2449, sell = 5 },
	{ itemName = "bone sword", clientId = 2450, buy = 75, sell = 20 },
	{ itemName = "bow", clientId = 2456, buy = 400, sell = 100 },
	{ itemName = "brass armor", clientId = 2465, buy = 450, sell = 150 },
	{ itemName = "brass helmet", clientId = 2460, buy = 120, sell = 30 },
	{ itemName = "brass legs", clientId = 2478, buy = 195, sell = 49 },
	{ itemName = "brass shield", clientId = 2511, buy = 65, sell = 25 },
	{ itemName = "carlin sword", clientId = 2395, buy = 473, sell = 118 },
	{ itemName = "chain armor", clientId = 2464, buy = 200, sell = 70 },
	{ itemName = "chain helmet", clientId = 2458, buy = 52, sell = 17 },
	{ itemName = "chain legs", clientId = 2648, buy = 80, sell = 25 },
	{ itemName = "clerical mace", clientId = 2423, buy = 540, sell = 170 },
	{ itemName = "club", clientId = 2382, buy = 5, sell = 1 },
	{ itemName = "coat", clientId = 2651, buy = 8, sell = 1 },
	{ itemName = "copper shield", clientId = 2530, sell = 50 },
	{ itemName = "crimson sword", clientId = 7385, buy = 610 },
	{ itemName = "crossbow", clientId = 2455, buy = 500, sell = 120 },
	{ itemName = "crowbar", clientId = 2416, buy = 260, sell = 50 },
	{ itemName = "crystalline arrow", clientId = 35793, buy = 20 },
	{ itemName = "dagger", clientId = 2379, buy = 5, sell = 2 },
	{ itemName = "diamond arrow", clientId = 55901, buy = 130 },
	{ itemName = "double axe", clientId = 2387, sell = 260 },
	{ itemName = "doublet", clientId = 2485, buy = 16, sell = 3 },
	{ itemName = "drill bolt", clientId = 36142, buy = 12 },
	{ itemName = "durable exercise axe", clientId = 55280, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise bow", clientId = 55282, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise club", clientId = 55281, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise shield", clientId = 44066, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise sword", clientId = 55279, buy = 1250000, count = 1800 },
	{ itemName = "dwarven shield", clientId = 2525, buy = 500, sell = 100 },
	{ itemName = "earth arrow", clientId = 7850, buy = 5 },
	{ itemName = "envenomed arrow", clientId = 36143, buy = 12 },
	{ itemName = "exercise axe", clientId = 48553, buy = 347222, count = 500 },
	{ itemName = "exercise bow", clientId = 48555, buy = 347222, count = 500 },
	{ itemName = "exercise club", clientId = 48554, buy = 347222, count = 500 },
	{ itemName = "exercise shield", clientId = 44065, buy = 347222, count = 500 },
	{ itemName = "exercise sword", clientId = 48552, buy = 347222, count = 500 },
	{ itemName = "fire sword", clientId = 2392, sell = 1000 },
	{ itemName = "flaming arrow", clientId = 7840, buy = 5 },
	{ itemName = "flash arrow", clientId = 7838, buy = 5 },
	{ itemName = "halberd", clientId = 2381, sell = 400 },
	{ itemName = "hand axe", clientId = 2380, buy = 8, sell = 4 },
	{ itemName = "hatchet", clientId = 2388, sell = 25 },
	{ itemName = "iron helmet", clientId = 2459, buy = 390, sell = 150 },
	{ itemName = "jacket", clientId = 2650, buy = 12, sell = 1 },
	{ itemName = "katana", clientId = 2412, sell = 35 },
	{ itemName = "lasting exercise axe", clientId = 55286, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise bow", clientId = 55288, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise club", clientId = 55287, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise shield", clientId = 44067, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise sword", clientId = 55285, buy = 10000000, count = 14400 },
	{ itemName = "leather armor", clientId = 2467, buy = 35, sell = 12 },
	{ itemName = "leather boots", clientId = 2643, buy = 10, sell = 2 },
	{ itemName = "leather helmet", clientId = 2461, buy = 12, sell = 4 },
	{ itemName = "leather legs", clientId = 2649, buy = 10, sell = 9 },
	{ itemName = "legion helmet", clientId = 2480, sell = 22 },
	{ itemName = "longsword", clientId = 2397, buy = 160, sell = 51 },
	{ itemName = "mace", clientId = 2398, buy = 90, sell = 30 },
	{ itemName = "morning star", clientId = 2394, buy = 430, sell = 100 },
	{ itemName = "onyx arrow", clientId = 7365, buy = 7 },
	{ itemName = "orcish axe", clientId = 2428, sell = 350 },
	{ itemName = "piercing bolt", clientId = 7363, buy = 5 },
	{ itemName = "plate armor", clientId = 2463, buy = 1200, sell = 400 },
	{ itemName = "plate legs", clientId = 2647, sell = 115 },
	{ itemName = "plate shield", clientId = 2510, buy = 125, sell = 45 },
	{ itemName = "power bolt", clientId = 2547, buy = 7 },
	{ itemName = "prismatic bolt", clientId = 36141, buy = 20 },
	{ itemName = "quiver", clientId = 55562, buy = 400 },
	{ itemName = "rapier", clientId = 2384, buy = 15, sell = 5 },
	{ itemName = "red quiver", clientId = 55849, buy = 400 },
	{ itemName = "royal spear", clientId = 7378, buy = 15 },
	{ itemName = "sabre", clientId = 2385, buy = 35, sell = 12 },
	{ itemName = "scale armor", clientId = 2483, buy = 260, sell = 75 },
	{ itemName = "shiver arrow", clientId = 7839, buy = 5 },
	{ itemName = "short sword", clientId = 2406, buy = 26, sell = 10 },
	{ itemName = "sickle", clientId = 2405, buy = 7, sell = 3 },
	{ itemName = "small axe", clientId = 2559, sell = 5 },
	{ itemName = "sniper arrow", clientId = 7364, buy = 5 },
	{ itemName = "soldier helmet", clientId = 2481, buy = 110, sell = 16 },
	{ itemName = "spear", clientId = 2389, buy = 9, sell = 3 },
	{ itemName = "spectral bolt", clientId = 55902, buy = 70 },
	{ itemName = "spike sword", clientId = 2383, buy = 8000, sell = 240 },
	{ itemName = "steel helmet", clientId = 2457, buy = 580, sell = 293 },
	{ itemName = "steel shield", clientId = 2509, buy = 240, sell = 80 },
	{ itemName = "studded armor", clientId = 2484, buy = 90, sell = 25 },
	{ itemName = "studded club", clientId = 2448, sell = 10 },
	{ itemName = "studded helmet", clientId = 2482, buy = 63, sell = 20 },
	{ itemName = "studded legs", clientId = 2468, buy = 50, sell = 15 },
	{ itemName = "studded shield", clientId = 2526, buy = 50, sell = 16 },
	{ itemName = "swampling club", clientId = 37824, sell = 40 },
	{ itemName = "sword", clientId = 2376, buy = 85, sell = 25 },
	{ itemName = "tarsal arrow", clientId = 34251, buy = 6 },
	{ itemName = "throwing knife", clientId = 2410, buy = 25, sell = 2 },
	{ itemName = "throwing star", clientId = 2399, buy = 42 },
	{ itemName = "two handed sword", clientId = 2377, buy = 950, sell = 450 },
	{ itemName = "viking helmet", clientId = 2473, buy = 265, sell = 66 },
	{ itemName = "viking shield", clientId = 2531, buy = 260, sell = 85 },
	{ itemName = "vortex bolt", clientId = 34252, buy = 6 },
	{ itemName = "war hammer", clientId = 2391, buy = 10000, sell = 450 },
	{ itemName = "wooden shield", clientId = 2512, buy = 15, sell = 5 },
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
if not ok then print("[NPC Canary] Willard: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
