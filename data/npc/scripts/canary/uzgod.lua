-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Uzgod"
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
	lookHead = 96,
	lookBody = 60,
	lookLegs = 97,
	lookFeet = 116,
}

npcConfig.flags = {
	floorchange = false,
	profession = "banker",
}
npcConfig.speechBubble = SPEECHBUBBLE_BANKER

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

	if MsgContains(message, "piece of draconian steel") and player:getStorageValue(62263) < 1 then
		npcHandler:say("You bringing me draconian steel and obsidian lance in exchange for obsidian knife?", npc, creature)
		npcHandler:setTopic(playerId, 15)
	elseif MsgContains(message, "yes") and npcHandler:getTopic(playerId) == 15 then
		if player:getItemCount(5889) >= 1 and player:getItemCount(2425) >= 1 then
			if player:removeItem(5889, 1) and player:removeItem(3820, 1) then
				npcHandler:say("Here you have it.", npc, creature)
				player:addItem(5908, 1)
				player:setStorageValue(62263, 1)
				npcHandler:setTopic(playerId, 0)
			end
		else
			npcHandler:say("You don't have these items.", npc, creature)
			npcHandler:setTopic(playerId, 0)
		end
	end

	if MsgContains(message, "pickaxe") then
		if player:getStorageValue(52501) == 1 and player:getStorageValue(52502) == 1 then
			npcHandler:say("True dwarven pickaxes having to be maded by true weaponsmith! You wanting to get pickaxe for explorer society?", npc, creature)
			npcHandler:setTopic(playerId, 1)
		end
	elseif MsgContains(message, "crimson sword") then
		if player:getStorageValue(62264) == 1 then
			npcHandler:say("Me don't sell crimson sword.", npc, creature)
			npcHandler:setTopic(playerId, 5)
		end
	elseif MsgContains(message, "forge") then
		if npcHandler:getTopic(playerId) == 5 then
			npcHandler:say("You telling me to forge one?! Especially for you? You making fun of me?", npc, creature)
			npcHandler:setTopic(playerId, 6)
		end
	elseif MsgContains(message, "brooch") then
		if player:getStorageValue(52501) == 3 and player:getStorageValue(52502) == 3 then
			npcHandler:say("You got me brooch?", npc, creature)
			npcHandler:setTopic(playerId, 3)
		end
	elseif MsgContains(message, "yes") then
		if npcHandler:getTopic(playerId) == 1 then
			npcHandler:say("Me order book quite full is. But telling you what: You getting me something me lost and Uzgod seeing that your pickaxe comes first. Jawoll! You interested?", npc, creature)
			npcHandler:setTopic(playerId, 2)
		elseif npcHandler:getTopic(playerId) == 2 then
			npcHandler:say("Good good. You listening: Me was stolen valuable heirloom. Brooch from my family. Good thing is criminal was caught. Bad thing is, criminal now in dwarven prison of dwacatra is and must have taken brooch with him ...", npc, creature)
			npcHandler:say("To get into dwacatra you having to get several keys. Each key opening way to other key until you get key to dwarven prison ...", npc, creature)
			npcHandler:say("Last key should be in the generals quarter near armory. Only General might have key to enter there too. But me not knowing how to enter Generals private room at barracks. You looking on your own ...", npc, creature)
			npcHandler:say("When got key, then you going down to dwarven prison and getting me that brooch. Tell me that you got brooch when having it.", npc, creature)
			npcHandler:setTopic(playerId, 0)
			player:setStorageValue(52501, 2)
			player:setStorageValue(62265, 1)
			player:setStorageValue(52502, 2)
		elseif npcHandler:getTopic(playerId) == 3 then
			if player:removeItem(4856, 1) then -----
				npcHandler:say("Thanking you for brooch. Me guessing you now want your pickaxe?", npc, creature)
				npcHandler:setTopic(playerId, 4)
			end
		elseif npcHandler:getTopic(playerId) == 4 then
			npcHandler:say("Here you have it.", npc, creature)
			player:addItem(4856, 1) -----
			player:setStorageValue(52501, 4)
			player:setStorageValue(52502, 4)
			npcHandler:setTopic(playerId, 0)
		elseif npcHandler:getTopic(playerId) == 9 then
			if player:getMoney() + player:getBankBalance() >= 250 and player:getItemCount(5880) >= 3 then
				if player:removeMoneyBank(250) and player:removeItem(5880, 3) then
					npcHandler:say("Ah, that's how me like me customers. Ok, me do this... <pling pling> ... another fine swing of the hammer here and there... <ploing>... here you have it!", npc, creature)
					player:addItem(7385, 1)
					player:setStorageValue(62264, 2)
					npcHandler:setTopic(playerId, 0)
				end
			end
		end
	elseif MsgContains(message, "no") then
		if npcHandler:getTopic(playerId) == 6 then
			npcHandler:say("Well. Thinking about it, me a smith, so why not. 1000 gold for your personal crimson sword. Ok?", npc, creature)
			npcHandler:setTopic(playerId, 7)
		elseif npcHandler:getTopic(playerId) == 7 then
			npcHandler:say("Too expensive?! You think me work is cheap? Well, if you want cheap, I can make cheap. Hrmpf. I make cheap sword for 300 gold. Ok?", npc, creature)
			npcHandler:setTopic(playerId, 8)
		elseif npcHandler:getTopic(playerId) == 8 then
			npcHandler:say("Cheap but good quality? Impossible. Unless... you bring material. Three iron ores, 250 gold. Okay?", npc, creature)
			npcHandler:setTopic(playerId, 9)
		end
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Hiho |PLAYERNAME|! Wanna weapon, eh?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Guut bye. Coming back soon.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Guut bye. Coming back soon.")

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "arrow", clientId = 2544, buy = 3 },
	{ itemName = "axe", clientId = 2386, buy = 20, sell = 7 },
	{ itemName = "battle axe", clientId = 2378, buy = 235, sell = 80 },
	{ itemName = "battle hammer", clientId = 2417, buy = 350, sell = 120 },
	{ itemName = "blue quiver", clientId = 55848, buy = 400 },
	{ itemName = "bolt", clientId = 2543, buy = 4 },
	{ itemName = "bone club", clientId = 2449, sell = 5 },
	{ itemName = "bone sword", clientId = 2450, buy = 75, sell = 20 },
	{ itemName = "bow", clientId = 2456, buy = 400 },
	{ itemName = "carlin sword", clientId = 2395, buy = 473, sell = 118 },
	{ itemName = "club", clientId = 2382, buy = 5, sell = 1 },
	{ itemName = "crossbow", clientId = 2455, buy = 500 },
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
	{ itemName = "halberd", clientId = 2381, sell = 310 },
	{ itemName = "hand axe", clientId = 2380, buy = 8, sell = 4 },
	{ itemName = "hatchet", clientId = 2388, sell = 25 },
	{ itemName = "katana", clientId = 2412, sell = 35 },
	{ itemName = "lasting exercise axe", clientId = 55286, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise bow", clientId = 55288, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise club", clientId = 55287, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise shield", clientId = 44067, buy = 10000000, count = 14400 },
	{ itemName = "lasting exercise sword", clientId = 55285, buy = 10000000, count = 14400 },
	{ itemName = "longsword", clientId = 2397, buy = 160, sell = 51 },
	{ itemName = "mace", clientId = 2398, buy = 90 },
	{ itemName = "morning star", clientId = 2394, buy = 430 },
	{ itemName = "quiver", clientId = 55562, buy = 400 },
	{ itemName = "rapier", clientId = 2384, buy = 15 },
	{ itemName = "red quiver", clientId = 55849, buy = 400 },
	{ itemName = "sabre", clientId = 2385, buy = 35 },
	{ itemName = "short sword", clientId = 2406, buy = 26 },
	{ itemName = "sickle", clientId = 2405, buy = 7 },
	{ itemName = "spear", clientId = 2389, buy = 9 },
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
if not ok then print("[NPC Canary] Uzgod: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
