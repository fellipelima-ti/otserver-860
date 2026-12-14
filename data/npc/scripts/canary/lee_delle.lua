-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Lee'Delle"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 140,
	lookHead = 78,
	lookBody = 76,
	lookLegs = 72,
	lookFeet = 96,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "banker",
}
npcConfig.speechBubble = SPEECHBUBBLE_BANKER

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Ask me if you need help!" },
	{ text = "Buy and sell everything you want here!" },
	{ text = "No need to run from shop to shop, my place is all that's needed!" },
	{ text = "Special offers for premium customers!" },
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

-- Basic keywords
keywordHandler:addKeyword({ "name" }, StdModule.say, { npcHandler = npcHandler, text = "My name is Lee'Delle." })
keywordHandler:addKeyword({ "job" }, StdModule.say, { npcHandler = npcHandler, text = "I'm a merchant. If you like to see my offers, just ask me for a {trade}." })
keywordHandler:addKeyword({ "time" }, StdModule.say, { npcHandler = npcHandler, text = "It's about |TIME|." })
keywordHandler:addKeyword({ "bank" }, StdModule.say, { npcHandler = npcHandler, text = "Well, it's a good idea to leave most of your money in the bank and only take what you need. That way your gold is safe." })
keywordHandler:addKeyword({ "cookie" }, StdModule.say, { npcHandler = npcHandler, text = "Oh no! I've got to watch what I eat. {Lily} loves cookies, though." })
keywordHandler:addKeyword({ "merchant" }, StdModule.say, { npcHandler = npcHandler, text = "There are many merchants in this village. Just ask them for a {trade} to see their offers. But I can promise you - my offers are the best around!" })
keywordHandler:addKeyword({ "how", "are", "you" }, StdModule.say, { npcHandler = npcHandler, text = "I'm fine. I'm delighted to welcome you as my customer." })
keywordHandler:addKeyword({ "information" }, StdModule.say, { npcHandler = npcHandler, text = "What kind of information do you need? I could tell you about different topics such as {equipment}, {monsters} or {Rookgaard} in general." })
keywordHandler:addKeyword({ "help" }, StdModule.say, { npcHandler = npcHandler, text = "How can I help you? Would you like to {trade} with me? I can also give you general {hints}. Or just ask me anything you'd like to know." })
keywordHandler:addKeyword({ "tibia" }, StdModule.say, { npcHandler = npcHandler, text = "You should really take some time and travel around the marvellous areas of Tibia. There's everything - ice islands, deserts, jungles and mountains!" })
keywordHandler:addKeyword({ "temple" }, StdModule.say, { npcHandler = npcHandler, text = "The temple is the place to go when you are very low on {health} or poisoned. Ask {Cipfried} for a heal - he usually notices emergencies by himself." })
keywordHandler:addKeyword({ "health" }, StdModule.say, { npcHandler = npcHandler, text = "Health potions will heal you for about 75 hit points. It can't hurt to carry one with you, just in case." })
keywordHandler:addKeyword({ "equipment" }, StdModule.say, { npcHandler = npcHandler, text = "Well, very important equipment would be a {backpack}, a {rope}, a {shovel}, a {weapon}, an {armor} and a {shield}. Maybe also a torch if you're heading into a dark {dungeon}." })
keywordHandler:addKeyword({ "fishing" }, StdModule.say, { npcHandler = npcHandler, text = "I sell fishing rods and worms in case you want to go fishing. Simply ask me for a {trade}." })
keywordHandler:addKeyword({ "weapon" }, StdModule.say, { npcHandler = npcHandler, text = "You could check out which weapons I offer by asking me for a {trade}. Don't be shy!" })
keywordHandler:addKeyword({ "food" }, StdModule.say, { npcHandler = npcHandler, text = "Oh, I'm sorry, that's one of the things I don't have for sale. But {Willie} or {Billy} surely have something to eat for you." })
keywordHandler:addKeyword({ "king" }, StdModule.say, { npcHandler = npcHandler, text = "The king supports our little village very much!" })
keywordHandler:addKeyword({ "academy" }, StdModule.say, { npcHandler = npcHandler, text = "In the academy you can get a lot of information from books. You can also try out a few things by yourself." })
keywordHandler:addKeyword({ "rookgaard" }, StdModule.say, { npcHandler = npcHandler, text = "Isn't it lovely here? You'll be surprised once you reach the {mainland} -  so much to explore!" })
keywordHandler:addKeyword({ "mainland" }, StdModule.say, { npcHandler = npcHandler, text = "Well, the mainland also consists of several continents. You can go there once you've reached level 8 and talked to the {oracle}." })
keywordHandler:addKeyword({ "monster" }, StdModule.say, { npcHandler = npcHandler, text = "Good monsters to start with are rats. They live in the {sewers} under the village of {Rookgaard}." })
keywordHandler:addKeyword({ "sell" }, StdModule.say, { npcHandler = npcHandler, text = "Just ask me for a {trade} to see what I buy from you." })
keywordHandler:addKeyword({ "dungeon" }, StdModule.say, { npcHandler = npcHandler, text = "Be careful down there! Make sure you bought enough {torches} and a {rope} or you might get lost." })
keywordHandler:addKeyword({ "sewer" }, StdModule.say, { npcHandler = npcHandler, text = "There are many sewer entrances throughout Rookgaard. If you want to know more details about monsters and dungeons, best talk to one of the guards." })

keywordHandler:addKeyword({ "offer" }, StdModule.say, { npcHandler = npcHandler, text = "Just ask me for a {trade} to see my offers. Apart from that, I also sell {footballs}." })
keywordHandler:addAliasKeyword({ "stuff" })
keywordHandler:addAliasKeyword({ "wares" })
keywordHandler:addAliasKeyword({ "buy" })

keywordHandler:addKeyword({ "quest" }, StdModule.say, { npcHandler = npcHandler, text = "I really love flowers. My favourites are {honey flowers}. Sadly, they are very rare on this isle. If you can find one for me, I'll give you a little reward." })
keywordHandler:addAliasKeyword({ "mission" })

keywordHandler:addKeyword({ "armor" }, StdModule.say, { npcHandler = npcHandler, text = "You could check out which armors or shields I offer by asking me for a {trade}. Don't be shy!" })
keywordHandler:addAliasKeyword({ "shield" })

keywordHandler:addKeyword({ "backpack" }, StdModule.say, { npcHandler = npcHandler, text = "Yes, I'm selling that. Simply ask me for a {trade} to view all my offers." })
keywordHandler:addAliasKeyword({ "rope" })
keywordHandler:addAliasKeyword({ "shovel" })
keywordHandler:addAliasKeyword({ "torch" })

keywordHandler:addKeyword({ "money" }, StdModule.say, { npcHandler = npcHandler, text = "Well, no gold, no deal. Earn gold by fighting {monsters} and picking up the things they carry. Sell it to {merchants} to make profit!" })
keywordHandler:addAliasKeyword({ "gold" })

-- Names
keywordHandler:addKeyword({ "hint" }, StdModule.rookgaardHints, { npcHandler = npcHandler })
keywordHandler:addKeyword({ "obi" }, StdModule.say, { npcHandler = npcHandler, text = "He sells {weapons}. However, I can offer you better deals than him!" })
keywordHandler:addKeyword({ "norma" }, StdModule.say, { npcHandler = npcHandler, text = "I'm glad she stopped selling stuff. There was too much of a competition going on!" })
keywordHandler:addKeyword({ "loui" }, StdModule.say, { npcHandler = npcHandler, text = "Sometimes, I see him walking outside the village near some hole." })
keywordHandler:addKeyword({ "santiago" }, StdModule.say, { npcHandler = npcHandler, text = "He dedicated his life to welcome newcomers to this island." })
keywordHandler:addKeyword({ "zirella" }, StdModule.say, { npcHandler = npcHandler, text = "Poor old woman, her son {Tom} never visits her." })
keywordHandler:addKeyword({ "al", "dee" }, StdModule.say, { npcHandler = npcHandler, text = "Al Dee has a general {equipment} store in the north-western part of the village." })
keywordHandler:addKeyword({ "amber" }, StdModule.say, { npcHandler = npcHandler, text = "She lives under the {academy}. Always nice to chat with her!" })
keywordHandler:addKeyword({ "billy" }, StdModule.say, { npcHandler = npcHandler, text = "He's a local farmer. If you need fresh {food} to regain health, it's a good place to go. He's only trading with premium adventurers, though." })
keywordHandler:addKeyword({ "willie" }, StdModule.say, { npcHandler = npcHandler, text = "He's a local farmer. If you need fresh {food} to regain your health, it's a good place to go. However, many monsters carry also food such as meat. Or you could simply pick {blueberries}." })
keywordHandler:addKeyword({ "cipfried" }, StdModule.say, { npcHandler = npcHandler, text = "Visiting Cipfried in the {temple} is a good idea if you are injured or poisoned. He can heal you." })
keywordHandler:addKeyword({ "dixi" }, StdModule.say, { npcHandler = npcHandler, text = "She's {Obi's} granddaughter and deals with {armors} and {shields}, just as I do." })
keywordHandler:addKeyword({ "hyacinth" }, StdModule.say, { npcHandler = npcHandler, text = "He mostly stays by himself. He's a hermit outside of town - good luck finding him." })
keywordHandler:addKeyword({ "lily" }, StdModule.say, { npcHandler = npcHandler, text = "She buys all {blueberries} and {cookies} you can find." })
keywordHandler:addKeyword({ "oracle" }, StdModule.say, { npcHandler = npcHandler, text = "You can find the oracle on the top floor of the {academy}, just above {Seymour}. Go there when you are level 8 to reach more areas of {Tibia}." })
keywordHandler:addKeyword({ "paulie" }, StdModule.say, { npcHandler = npcHandler, text = "He is the {bank} clerk, just below the academy." })
keywordHandler:addKeyword({ "seymour" }, StdModule.say, { npcHandler = npcHandler, text = "Seymour is a teacher running the {academy}. He has a lot of important {information} about Tibia." })
keywordHandler:addKeyword({ "tom" }, StdModule.say, { npcHandler = npcHandler, text = "He's the local tanner. You could try selling fresh corpses or leather to him." })
keywordHandler:addKeyword({ "dallheim" }, StdModule.say, { npcHandler = npcHandler, text = "He is a great warrior and our protector." })
keywordHandler:addAliasKeyword({ "zerbrus" })

-- Football
local footballKeyword = keywordHandler:addKeyword({ "football" }, StdModule.say, { npcHandler = npcHandler, text = "Do you want to buy a football for 111 gold?" })
footballKeyword:addChildKeyword({ "yes" }, StdModule.say, { npcHandler = npcHandler, text = "Here you go.", reset = true }, function(player)
	return player:getMoney() + player:getBankBalance() >= 111
end, function(player)
	if player:removeMoneyBank(111) then
		player:addItem(2109, 1)
	end
end)
footballKeyword:addChildKeyword({ "yes" }, StdModule.say, { npcHandler = npcHandler, text = "You don't have enough money.", reset = true })
footballKeyword:addChildKeyword({ "" }, StdModule.say, { npcHandler = npcHandler, text = "Oh, but it's fun to play!", reset = true })

-- Honey Flower
keywordHandler:addKeyword({ "honey", "flower" }, StdModule.say, { npcHandler = npcHandler, text = "Oh, thank you so much! Please take this piece of armor as reward." }, function(player)
	return player:getItemCount(2103) > 0
end, function(player)
	player:removeItem(3738, 1)
	player:addItem(2468, 1)
end)
keywordHandler:addKeyword({ "honey", "flower" }, StdModule.say, { npcHandler = npcHandler, text = "Honey flowers are my favourites <sighs>." })

npcHandler:setMessage(MESSAGE_WALKAWAY, "Bye, bye.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Bye, bye, |PLAYERNAME|.")
npcHandler:setMessage(MESSAGE_SENDTRADE, "Sure, take a look, honey.")
npcHandler:setMessage(MESSAGE_GREET, "Nice to see you, |PLAYERNAME|! Ask me for a {trade} if you like to see my exclusive offers.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "axe", clientId = 2386, buy = 18, sell = 7 },
	{ itemName = "backpack", clientId = 1988, buy = 9 },
	{ itemName = "bag", clientId = 1987, buy = 4 },
	{ itemName = "bone club", clientId = 2449, sell = 5 },
	{ itemName = "brass helmet", clientId = 2460, sell = 22 },
	{ itemName = "brass shield", clientId = 2511, sell = 25 },
	{ itemName = "chain armor", clientId = 2464, sell = 40 },
	{ itemName = "chain helmet", clientId = 2458, buy = 49, sell = 12 },
	{ itemName = "coat", clientId = 2651, buy = 7 },
	{ itemName = "copper shield", clientId = 2530, sell = 50 },
	{ itemName = "dagger", clientId = 2379, buy = 4, sell = 2 },
	{ itemName = "doublet", clientId = 2485, buy = 14, sell = 3 },
	{ itemName = "fishing rod", clientId = 2580, buy = 140, sell = 30 },
	{ itemName = "hand axe", clientId = 2380, buy = 7, sell = 4 },
	{ itemName = "hatchet", clientId = 2388, sell = 25 },
	{ itemName = "jacket", clientId = 2650, buy = 9 },
	{ itemName = "katana", clientId = 2412, sell = 35 },
	{ itemName = "leather armor", clientId = 2467, buy = 22, sell = 5 },
	{ itemName = "leather boots", clientId = 2643, sell = 2 },
	{ itemName = "leather helmet", clientId = 2461, buy = 11, sell = 3 },
	{ itemName = "leather legs", clientId = 2649, buy = 9, sell = 2 },
	{ itemName = "legion helmet", clientId = 2480, sell = 22 },
	{ itemName = "mace", clientId = 2398, sell = 30 },
	{ itemName = "machete", clientId = 2420, sell = 6 },
	{ itemName = "plate shield", clientId = 2510, sell = 40 },
	{ itemName = "rapier", clientId = 2384, buy = 13, sell = 5 },
	{ itemName = "rope", clientId = 2120, buy = 45, sell = 8 },
	{ itemName = "sabre", clientId = 2385, buy = 22, sell = 12 },
	{ itemName = "scroll", clientId = 1949, buy = 5 },
	{ itemName = "scythe", clientId = 2550, buy = 10, sell = 3 },
	{ itemName = "short sword", clientId = 2406, buy = 26, sell = 10 },
	{ itemName = "shovel", clientId = 2554, buy = 9, sell = 2 },
	{ itemName = "sickle", clientId = 2405, sell = 2 },
	{ itemName = "sickle", clientId = 2405, buy = 7 },
	{ itemName = "spear", clientId = 2389, buy = 9, sell = 3 },
	{ itemName = "studded armor", clientId = 2484, sell = 10 },
	{ itemName = "studded helmet", clientId = 2482, buy = 58, sell = 20 },
	{ itemName = "studded legs", clientId = 2468, sell = 15 },
	{ itemName = "studded shield", clientId = 2526, buy = 47, sell = 16 },
	{ itemName = "sword", clientId = 2376, sell = 25 },
	{ itemName = "torch", clientId = 2050, buy = 2 },
	{ itemName = "viking helmet", clientId = 2473, sell = 25 },
	{ itemName = "waterball", clientId = 7956, buy = 200 },
	{ itemName = "wooden shield", clientId = 2512, buy = 13, sell = 3 },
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
if not ok then print("[NPC Canary] Lee'Delle: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
