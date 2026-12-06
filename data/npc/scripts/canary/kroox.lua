-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Kroox"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 160,
	lookHead = 0,
	lookBody = 120,
	lookLegs = 82,
	lookFeet = 95,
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

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	if MsgContains(message, "sam sent me") or MsgContains(message, "sam send me") then
		if player:getStorageValue(62169) == 1 then
			npcHandler:say({
				"Oh, so its you, he wrote me about? Sadly I have no dwarven armor in stock. But I give you the permission to retrive one from the mines. ...",
				"The problem is, some giant spiders made the tunnels where the storage is their new home. Good luck.",
			}, npc, creature)
			player:setStorageValue(62169, 2)
			player:setStorageValue(62170, 1)
		end
	elseif message == "lokurs measurements" then
		if player:getStorageValue(62037) >= 7 and player:getStorageValue(62171) ~= 1 then
			npcHandler:say("Hm, well I guess its ok to tell you ... <tells you about Lokurs measurements> ", npc, creature)
			player:setStorageValue(62037, player:getStorageValue(62037) + 1)
			player:setStorageValue(62171, 1)
		else
			npcHandler:say("...", npc, creature)
			npcHandler:setTopic(playerId, 0)
		end
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Welcome to Kroox Quality Armor, |PLAYERNAME|! Wanna take a look, ask me for a trade.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "battle shield", clientId = 2513, sell = 95 },
	{ itemName = "brass armor", clientId = 2465, buy = 450, sell = 150 },
	{ itemName = "brass helmet", clientId = 2460, buy = 120, sell = 30 },
	{ itemName = "brass legs", clientId = 2478, buy = 195, sell = 49 },
	{ itemName = "brass shield", clientId = 2511, buy = 65, sell = 25 },
	{ itemName = "carlin sword", clientId = 2395, buy = 473, sell = 118 },
	{ itemName = "chain armor", clientId = 2464, buy = 200, sell = 70 },
	{ itemName = "chain helmet", clientId = 2458, buy = 52, sell = 17 },
	{ itemName = "chain legs", clientId = 2648, buy = 80, sell = 25 },
	{ itemName = "coat", clientId = 2651, buy = 8, sell = 1 },
	{ itemName = "copper shield", clientId = 2530, sell = 50 },
	{ itemName = "devil helmet", clientId = 2462, sell = 450 },
	{ itemName = "doublet", clientId = 2485, buy = 16, sell = 3 },
	{ itemName = "dwarven shield", clientId = 2525, buy = 500, sell = 100 },
	{ itemName = "iron helmet", clientId = 2459, buy = 390, sell = 150 },
	{ itemName = "jacket", clientId = 2650, buy = 12, sell = 1 },
	{ itemName = "knight legs", clientId = 2477, sell = 375 },
	{ itemName = "leather armor", clientId = 2467, buy = 35, sell = 12 },
	{ itemName = "leather boots", clientId = 2643, buy = 10, sell = 2 },
	{ itemName = "leather helmet", clientId = 2461, buy = 12, sell = 4 },
	{ itemName = "leather legs", clientId = 2649, buy = 10, sell = 9 },
	{ itemName = "legion helmet", clientId = 2480, sell = 22 },
	{ itemName = "plate armor", clientId = 2463, buy = 1200, sell = 400 },
	{ itemName = "plate legs", clientId = 2647, sell = 115 },
	{ itemName = "plate shield", clientId = 2510, buy = 125, sell = 45 },
	{ itemName = "scale armor", clientId = 2483, buy = 260, sell = 75 },
	{ itemName = "small axe", clientId = 2559, sell = 5 },
	{ itemName = "soldier helmet", clientId = 2481, buy = 110, sell = 16 },
	{ itemName = "steel helmet", clientId = 2457, buy = 580, sell = 293 },
	{ itemName = "steel shield", clientId = 2509, buy = 240, sell = 80 },
	{ itemName = "studded armor", clientId = 2484, buy = 90, sell = 25 },
	{ itemName = "studded helmet", clientId = 2482, buy = 63, sell = 20 },
	{ itemName = "studded legs", clientId = 2468, buy = 50, sell = 15 },
	{ itemName = "studded shield", clientId = 2526, buy = 50, sell = 16 },
	{ itemName = "viking helmet", clientId = 2473, buy = 265, sell = 66 },
	{ itemName = "viking shield", clientId = 2531, buy = 260, sell = 85 },
	{ itemName = "warrior helmet", clientId = 2475, sell = 696 },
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
if not ok then print("[NPC Canary] Kroox: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
