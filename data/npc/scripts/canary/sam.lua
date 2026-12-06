-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Sam"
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
	lookHead = 38,
	lookBody = 113,
	lookLegs = 67,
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
	{ text = "Hello there, adventurer! Need a deal in weapons or armor? I'm your man!" },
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

	if MsgContains(message, "adorn") or MsgContains(message, "outfit") or MsgContains(message, "addon") then
		local addonProgress = player:getStorageValue(62231)
		if addonProgress == 5 then
			player:setStorageValue(62232, 6)
			player:setStorageValue(62231, 6)
			player:setStorageValue(62233, os.time() + 7200) -- 2 hours
			npcHandler:say("Oh, Gregor sent you? I see. It will be my pleasure to adorn your helmet. Please give me some time to finish it.", npc, creature)
		elseif addonProgress == 6 then
			if player:getStorageValue(62233) < os.time() then
				player:setStorageValue(62232, 0)
				player:setStorageValue(62231, 7)
				player:setStorageValue(62024, math.min(0, player:getStorageValue(62024) - 1))
				player:addOutfitAddon(131, 2)
				player:addOutfitAddon(139, 2)
				player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
				npcHandler:say("Just in time, |PLAYERNAME|. Your helmet is finished, I hope you like it.", npc, creature)
			else
				npcHandler:say("Please have some patience, |PLAYERNAME|. Forging is hard work!", npc, creature)
			end
		elseif addonProgress == 7 then
			npcHandler:say("I think it's one of my masterpieces.", npc, creature)
		else
			npcHandler:say("Sorry, but without the permission of Gregor I cannot help you with this matter.", npc, creature)
		end
	elseif MsgContains(message, "old backpack") or MsgContains(message, "backpack") then
		if player:getStorageValue(62169) < 1 then
			npcHandler:say("What? Are you telling me you found my old adventurer's backpack that I lost years ago??", npc, creature)
			npcHandler:setTopic(playerId, 1)
		end
	elseif MsgContains(message, "2000 steel shields") then
		if player:getStorageValue(52566) ~= 29 or player:getStorageValue(52563) == 2 then
			npcHandler:say("My offers are weapons, armors, helmets, legs, and shields. If you'd like to see my offers, ask me for a {trade}.", npc, creature)
			return true
		end

		npcHandler:say("What? You want to buy 2000 steel shields??", npc, creature)
		npcHandler:setTopic(playerId, 2)
	elseif MsgContains(message, "contract") then
		if player:getStorageValue(52563) == 0 then
			npcHandler:say("Have you signed the contract?", npc, creature)
			npcHandler:setTopic(playerId, 4)
		end
	elseif MsgContains(message, "yes") then
		if npcHandler:getTopic(playerId) == 1 then
			if player:removeItem(4224, 1) then
				npcHandler:say({
					"Thank you very much! This brings back good old memories! Please, as a reward, travel to Kazordoon and ask my old friend Kroox to provide you a special dwarven armor. ...",
					"I will mail him about you immediately. Just tell him, his old buddy Sam is sending you.",
				}, npc, creature)
				player:setStorageValue(62169, 1)
				player:addAchievement("Backpack Tourist")
			else
				npcHandler:say("You don't have it...", npc, creature)
			end
			npcHandler:setTopic(playerId, 0)
		elseif npcHandler:getTopic(playerId) == 2 then
			npcHandler:say("I can't believe it. Finally I will be rich! I could move to Edron and enjoy my retirement! But ... wait a minute! I will not start working without a contract! Are you willing to sign one?", npc, creature)
			npcHandler:setTopic(playerId, 3)
		elseif npcHandler:getTopic(playerId) == 3 then
			player:addItem(7492, 1)
			npcHandler:say("Fine! Here is the contract. Please sign it. Talk to me about it again when you're done.", npc, creature)
			npcHandler:setTopic(playerId, 0)
		elseif npcHandler:getTopic(playerId) == 4 then
			if not player:removeItem(8225, 1) then
				npcHandler:say("You don't have a signed contract.", npc, creature)
				npcHandler:setTopic(playerId, 0)
				return true
			end

			player:setStorageValue(52563, 1)
			npcHandler:say("Excellent! I will start working right away! Now that I am going to be rich, I will take the opportunity to tell some people what I REALLY think about them!", npc, creature)
			npcHandler:setTopic(playerId, 0)
		end
	elseif MsgContains(message, "no") then
		if npcHandler:getTopic(playerId) == 1 then
			npcHandler:say("Then no.", npc, creature)
		elseif table.contains({ 2, 3, 4 }, npcHandler:getTopic(playerId)) then
			npcHandler:say("This deal sounded too good to be true anyway.", npc, creature)
		end
		npcHandler:setTopic(playerId, 0)
	end
	return true
end

keywordHandler:addKeyword({ "job" }, StdModule.say, { npcHandler = npcHandler, text = "I am the blacksmith. If you need weapons or armor - just ask me." })

npcHandler:setMessage(MESSAGE_GREET, "Welcome to my shop, adventurer |PLAYERNAME|! I {trade} with weapons and armor.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Good bye and come again, |PLAYERNAME|.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good bye and come again.")

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
-- Dialogue keywords the NPC answers on the official server
keywordHandler:addKeyword({ "excalibug" }, StdModule.say, { npcHandler = npcHandler, text = "It is rumoured to be a weapon beyond mortal craftsmanship." })
keywordHandler:addKeyword({ "ferumbras" }, StdModule.say, { npcHandler = npcHandler, text = "A threat for mankind! Buy weapons to be ready to face him." })
keywordHandler:addKeyword({ "tibianus" }, StdModule.say, { npcHandler = npcHandler, text = "The king supports Tibia's economy a lot." })
keywordHandler:addKeyword({ "eclesius" }, StdModule.say, { npcHandler = npcHandler, text = "Yes, I know that guy. He's a good customer at Frodo's. We don't really chat though." })
keywordHandler:addKeyword({ "quentin" }, StdModule.say, { npcHandler = npcHandler, text = "He is a monk of some kind!" })
keywordHandler:addKeyword({ "dungeon" }, StdModule.say, { npcHandler = npcHandler, text = "Below our city are the sewers and I heard about a passage to the deeper dungeons." })
keywordHandler:addKeyword({ "monster" }, StdModule.say, { npcHandler = npcHandler, text = "Yeah, these awful beasts. They live in the forests near the city and in the sewers and dungeons." })
keywordHandler:addKeyword({ "general" }, StdModule.say, { npcHandler = npcHandler, text = "A warrior who is a joy for Banor." })
keywordHandler:addKeyword({ "harkath" }, StdModule.say, { npcHandler = npcHandler, text = "A warrior who is a joy for Banor." })
keywordHandler:addKeyword({ "passage" }, StdModule.say, { npcHandler = npcHandler, text = "Don't ask me. I have never been there." })
keywordHandler:addKeyword({ "sandals" }, StdModule.say, { npcHandler = npcHandler, text = "Sandals? I don't sell those. I only wear some myself, they're in the chest beside my bed. But they're not for sale, of course!" })
keywordHandler:addKeyword({ "muriel" }, StdModule.say, { npcHandler = npcHandler, text = "Sorcerers seldom need my skills." })
keywordHandler:addKeyword({ "baxter" }, StdModule.say, { npcHandler = npcHandler, text = "A fine warrior." })
keywordHandler:addKeyword({ "gregor" }, StdModule.say, { npcHandler = npcHandler, text = "His guild relies heavily on my wares." })
keywordHandler:addKeyword({ "donald" }, StdModule.say, { npcHandler = npcHandler, text = "The McRonalds are the local farmers, aren't they?" })
keywordHandler:addKeyword({ "marvik" }, StdModule.say, { npcHandler = npcHandler, text = "I never visited his ... cave or whatever it's called." })
keywordHandler:addKeyword({ "oswald" }, StdModule.say, { npcHandler = npcHandler, text = "Oswald isn't one of the most liked people in this city." })
keywordHandler:addKeyword({ "frodo" }, StdModule.say, { npcHandler = npcHandler, text = "I don't like crowded places like his bar." })
keywordHandler:addKeyword({ "lugri" }, StdModule.say, { npcHandler = npcHandler, text = "I just know some rumours that he is a follower of evil." })
keywordHandler:addKeyword({ "elane" }, StdModule.say, { npcHandler = npcHandler, text = "Oh, I hardly know her." })
keywordHandler:addKeyword({ "sewer" }, StdModule.say, { npcHandler = npcHandler, text = "Below our city are the sewers and I heard about a passage to the deeper dungeons." })
keywordHandler:addKeyword({ "lynda" }, StdModule.say, { npcHandler = npcHandler, text = "Uhm! <blushes>" })
keywordHandler:addKeyword({ "name" }, StdModule.say, { npcHandler = npcHandler, text = "My name is Samuel, but you can call me Sam." })
keywordHandler:addKeyword({ "king" }, StdModule.say, { npcHandler = npcHandler, text = "The king supports Tibia's economy a lot." })
keywordHandler:addKeyword({ "bozo" }, StdModule.say, { npcHandler = npcHandler, text = "He is funny now and then." })
keywordHandler:addKeyword({ "gorn" }, StdModule.say, { npcHandler = npcHandler, text = "He can tell a tale or two about his adventures with baxter in their younger days." })
keywordHandler:addKeyword({ "army" }, StdModule.say, { npcHandler = npcHandler, text = "I supply the army with weapons and armor." })
keywordHandler:addKeyword({ "news" }, StdModule.say, { npcHandler = npcHandler, text = "I know nothing of interest." })
keywordHandler:addKeyword({ "sam" }, StdModule.say, { npcHandler = npcHandler, text = "I was named after my grandfather." })

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "axe", clientId = 2386, buy = 20, sell = 7 },
	{ itemName = "battle axe", clientId = 2378, buy = 235, sell = 80 },
	{ itemName = "battle hammer", clientId = 2417, buy = 350, sell = 120 },
	{ itemName = "battle shield", clientId = 2513, sell = 95 },
	{ itemName = "bone club", clientId = 2449, sell = 5 },
	{ itemName = "bone sword", clientId = 2450, buy = 75, sell = 20 },
	{ itemName = "brass armor", clientId = 2465, buy = 450, sell = 150 },
	{ itemName = "brass helmet", clientId = 2460, buy = 120, sell = 30 },
	{ itemName = "brass legs", clientId = 2478, buy = 195, sell = 49 },
	{ itemName = "brass shield", clientId = 2511, buy = 65, sell = 25 },
	{ itemName = "carlin sword", clientId = 2395, buy = 473, sell = 118 },
	{ itemName = "chain armor", clientId = 2464, buy = 200, sell = 70 },
	{ itemName = "chain helmet", clientId = 2458, buy = 52, sell = 17 },
	{ itemName = "chain legs", clientId = 2648, buy = 80, sell = 25 },
	{ itemName = "club", clientId = 2382, buy = 5, sell = 1 },
	{ itemName = "coat", clientId = 2651, buy = 8, sell = 1 },
	{ itemName = "copper shield", clientId = 2530, sell = 50 },
	{ itemName = "crowbar", clientId = 2416, buy = 260, sell = 50 },
	{ itemName = "dagger", clientId = 2379, buy = 5, sell = 2 },
	{ itemName = "double axe", clientId = 2387, sell = 260 },
	{ itemName = "doublet", clientId = 2485, buy = 16, sell = 3 },
	{ itemName = "durable exercise axe", clientId = 55280, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise bow", clientId = 55282, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise club", clientId = 55281, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise shield", clientId = 44066, buy = 1250000, count = 1800 },
	{ itemName = "durable exercise sword", clientId = 55279, buy = 1250000, count = 1800 },
	{ itemName = "dwarven shield", clientId = 2525, buy = 500, sell = 100 },
	{ itemName = "exercise axe", clientId = 48553, buy = 347222, count = 500 },
	{ itemName = "exercise bow", clientId = 48555, buy = 347222, count = 500 },
	{ itemName = "exercise club", clientId = 48554, buy = 347222, count = 500 },
	{ itemName = "exercise shield", clientId = 44065, buy = 347222, count = 500 },
	{ itemName = "exercise sword", clientId = 48552, buy = 347222, count = 500 },
	{ itemName = "fire sword", clientId = 2392, sell = 1000 },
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
	{ itemName = "magic plate armor", clientId = 2472, sell = 6400 },
	{ itemName = "morning star", clientId = 2394, buy = 430, sell = 100 },
	{ itemName = "orcish axe", clientId = 2428, sell = 350 },
	{ itemName = "plate armor", clientId = 2463, buy = 1200, sell = 400 },
	{ itemName = "plate legs", clientId = 2647, sell = 115 },
	{ itemName = "plate shield", clientId = 2510, buy = 125, sell = 45 },
	{ itemName = "rapier", clientId = 2384, buy = 15, sell = 5 },
	{ itemName = "sabre", clientId = 2385, buy = 35, sell = 12 },
	{ itemName = "scale armor", clientId = 2483, buy = 260, sell = 75 },
	{ itemName = "short sword", clientId = 2406, buy = 26, sell = 10 },
	{ itemName = "sickle", clientId = 2405, buy = 7, sell = 3 },
	{ itemName = "small axe", clientId = 2559, sell = 5 },
	{ itemName = "soldier helmet", clientId = 2481, buy = 110, sell = 16 },
	{ itemName = "spike sword", clientId = 2383, buy = 8000, sell = 240 },
	{ itemName = "steel helmet", clientId = 2457, buy = 580, sell = 293 },
	{ itemName = "steel shield", clientId = 2509, buy = 240, sell = 80 },
	{ itemName = "studded armor", clientId = 2484, buy = 90, sell = 25 },
	{ itemName = "studded club", clientId = 2448, sell = 10 },
	{ itemName = "studded helmet", clientId = 2482, buy = 63, sell = 20 },
	{ itemName = "studded legs", clientId = 2468, buy = 50, sell = 15 },
	{ itemName = "studded shield", clientId = 2526, buy = 50, sell = 16 },
	{ itemName = "sword", clientId = 2376, buy = 85, sell = 25 },
	{ itemName = "throwing knife", clientId = 2410, buy = 25, sell = 2 },
	{ itemName = "two handed sword", clientId = 2377, buy = 950, sell = 450 },
	{ itemName = "viking helmet", clientId = 2473, buy = 265, sell = 66 },
	{ itemName = "viking shield", clientId = 2531, buy = 260, sell = 85 },
	{ itemName = "war hammer", clientId = 2391, buy = 10000, sell = 470 },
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
if not ok then print("[NPC Canary] Sam: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
