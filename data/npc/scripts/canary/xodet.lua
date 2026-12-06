-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Xodet"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 130,
	lookHead = 19,
	lookBody = 86,
	lookLegs = 87,
	lookFeet = 95,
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
		{ itemName = "ultimate health potion", clientId = 8473, buy = 379 },
		{ itemName = "vial", clientId = 11396, sell = 5 },
	},
	["runes"] = {
		{ itemName = "avalanche rune", clientId = 2274, buy = 64 },
		{ itemName = "blank rune", clientId = 2260, buy = 10 },
		{ itemName = "chameleon rune", clientId = 2291, buy = 210 },
		{ itemName = "convince creature rune", clientId = 2290, buy = 80 },
		{ itemName = "cure poison rune", clientId = 2266, buy = 65 },
		{ itemName = "destroy field rune", clientId = 2261, buy = 15 },
		{ itemName = "energy field rune", clientId = 2277, buy = 38 },
		{ itemName = "energy wall rune", clientId = 2279, buy = 85 },
		{ itemName = "explosion rune", clientId = 2313, buy = 31 },
		{ itemName = "fire bomb rune", clientId = 2305, buy = 147 },
		{ itemName = "fire field rune", clientId = 2301, buy = 28 },
		{ itemName = "fire wall rune", clientId = 2303, buy = 61 },
		{ itemName = "great fireball rune", clientId = 2304, buy = 64 },
		{ itemName = "heavy magic missile rune", clientId = 2311, buy = 12 },
		{ itemName = "intense healing rune", clientId = 2265, buy = 95 },
		{ itemName = "light magic missile rune", clientId = 2287, buy = 4 },
		{ itemName = "poison field rune", clientId = 2285, buy = 21 },
		{ itemName = "poison wall rune", clientId = 2289, buy = 52 },
		{ itemName = "stalagmite rune", clientId = 2292, buy = 12 },
		{ itemName = "sudden death rune", clientId = 2268, buy = 162 },
		{ itemName = "ultimate healing rune", clientId = 2273, buy = 175 },
	},
	["wands"] = {
		{ itemName = "moonlight rod", clientId = 2186, buy = 1000 },
		{ itemName = "necrotic rod", clientId = 2185, buy = 5000 },
		{ itemName = "snakebite rod", clientId = 2182, buy = 500 },
		{ itemName = "springsprout rod", clientId = 8912, buy = 18000 },
		{ itemName = "terra rod", clientId = 2181, buy = 10000 },
		{ itemName = "wand of cosmic energy", clientId = 2189, buy = 10000 },
		{ itemName = "wand of decay", clientId = 2188, buy = 5000 },
		{ itemName = "wand of dragonbreath", clientId = 2191, buy = 1000 },
		{ itemName = "wand of vortex", clientId = 2190, buy = 500 },
	},
	["exercise weapons"] = {
		{ itemName = "durable exercise rod", clientId = 55283, buy = 1250000, count = 1800 },
		{ itemName = "durable exercise wand", clientId = 55284, buy = 1250000, count = 1800 },
		{ itemName = "exercise rod", clientId = 48556, buy = 347222, count = 500 },
		{ itemName = "exercise wand", clientId = 48557, buy = 347222, count = 500 },
		{ itemName = "lasting exercise rod", clientId = 55289, buy = 10000000, count = 14400 },
		{ itemName = "lasting exercise wand", clientId = 55290, buy = 10000000, count = 14400 },
	},
	["others"] = {
		{ itemName = "spellwand", clientId = 7735, sell = 299 },
	},
	["shields"] = {
		{ itemName = "spellbook", clientId = 6120, buy = 150 },
	},
}

npcConfig.shop = {}
for _, categoryTable in pairs(itemsTable) do
	for _, itemTable in ipairs(categoryTable) do
		table.insert(npcConfig.shop, itemTable)
	end
end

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

local items = {
	[VOCATION.BASE_ID.SORCERER] = 3074,
	[VOCATION.BASE_ID.DRUID] = 3066,
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local categoryTable = itemsTable[message:lower()]
	local itemId = items[player:getVocation():getBaseId()]
	if MsgContains(message, "first rod") or MsgContains(message, "first wand") then
		if player:isMage() then
			if player:getStorageValue(62011) == -1 then
				npcHandler:say("So you ask me for a {" .. ItemType(itemId):getName() .. "} to begin your adventure?", npc, creature)
				npcHandler:setTopic(playerId, 1)
			else
				npcHandler:say("What? I have already gave you one {" .. ItemType(itemId):getName() .. "}!", npc, creature)
			end
		else
			npcHandler:say("Sorry, you aren't a druid either a sorcerer.", npc, creature)
		end
	elseif MsgContains(message, "yes") then
		if npcHandler:getTopic(playerId) == 1 then
			player:addItem(itemId, 1)
			npcHandler:say("Here you are young adept, take care yourself.", npc, creature)
			player:setStorageValue(62011, 1)
		end
		npcHandler:setTopic(playerId, 0)
	elseif MsgContains(message, "no") and npcHandler:getTopic(playerId) == 1 then
		npcHandler:say("Ok then.", npc, creature)
		npcHandler:setTopic(playerId, 0)
	elseif categoryTable then
		local remainingCategories = npc:getRemainingShopCategories(message:lower(), itemsTable)
		npcHandler:say("Of course, just browse through my wares. You can also look at " .. remainingCategories .. ".", npc, player)
		npc:openShopWindowTable(player, categoryTable)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(
	MESSAGE_GREET,
	"Oh, please come in, |PLAYERNAME| If you need magical equipment such as {runes} or {wands}, just ask me for a {trade}."
)
npcHandler:setMessage(MESSAGE_SENDTRADE, "Of course, just browse through my wares. Or do you want to look only at " .. GetFormattedShopCategoryNames(itemsTable) .. ".")
npcHandler:setMessage(MESSAGE_FAREWELL, "Good bye and come again.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good bye and come again.")
-- Dialogue keywords the NPC answers on the official server
keywordHandler:addKeyword({ "disintegrate rune" }, StdModule.say, { npcHandler = npcHandler, text = "Sorry, but runes of this type can't be purchased here." })
keywordHandler:addKeyword({ "life fluid" }, StdModule.say, { npcHandler = npcHandler, text = "Sorry, we removed the old life and mana fluids from our assortment. However, we offer health, spirit and mana potions in up to four sizes, just ask me for a trade." })
keywordHandler:addKeyword({ "mana fluid" }, StdModule.say, { npcHandler = npcHandler, text = "Sorry, we removed the old life and mana fluids from our assortment. However, we offer health, spirit and mana potions in up to four sizes, just ask me for a trade." })
keywordHandler:addKeyword({ "eclesius" }, StdModule.say, { npcHandler = npcHandler, text = "Eclesius is a good old friend of mine." })
keywordHandler:addKeyword({ "sorcerer" }, StdModule.say, { npcHandler = npcHandler, text = "There is a sorcerer guild in Thais. Just go to the south west of the town, it is easy to find." })
keywordHandler:addKeyword({ "name" }, StdModule.say, { npcHandler = npcHandler, text = "I'm Xodet, the owner of this shop." })
keywordHandler:addKeyword({ "job" }, StdModule.say, { npcHandler = npcHandler, text = "I'm a sorcerer and trade all kinds of magic items." })

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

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
if not ok then print("[NPC Canary] Xodet: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
